#!/system/bin/sh
# SPDX-License-Identifier: GPL-2.0

package=me.phh.ims
module_dir=${0%/*}
log_file="$module_dir/ims-watchdog.log"
visible_log=/data/local/tmp/ims-watchdog.log
unbound_checks=0
umask 022

log_event() {
    size=$(wc -c < "$log_file")
    if [ "$size" -ge 200000 ]; then
        mv -f "$log_file" "$log_file.1"
        : > "$log_file"
    fi
    # Write through the private file, since shell can modify /data/local/tmp.
    if ! [ "$log_file" -ef "$visible_log" ]; then
        rm -f "$visible_log"
        chcon u:object_r:shell_data_file:s0 "$log_file" 2>/dev/null
        ln -T "$log_file" "$visible_log"
    fi
    printf '%s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" >> "$log_file"
}

restart_ims() {
    log_event "$1"
    am force-stop "$package"
    sleep 2
    cmd phone ims set-ims-service -s 0 -c -f 0,1 "$package"
    cmd phone ims enable -s 0
    unbound_checks=0
}

ipv6_socket_state() {
    awk -v uid="$1" '
        FILENAME == ARGV[1] {
            addresses[tolower($1)] = 1
            next
        }
        $8 == uid {
            split($2, endpoint, ":")
            if (length(endpoint[1]) != 32 || endpoint[1] ~ /^0+$/) next
            # procfs prints IPv6 in host byte order within each 32-bit word.
            address = ""
            for (word = 1; word <= 32; word += 8)
                for (byte = word + 6; byte >= word; byte -= 2)
                    address = address tolower(substr(endpoint[1], byte, 2))
            bound = 1
            if (!(address in addresses)) stale = 1
        }
        END {
            if (stale) print "stale"
            else if (bound) print "bound"
            else print "unbound"
        }
    ' /proc/net/if_inet6 "/proc/$2/net/udp6"
}

touch "$log_file" || exit 1
chmod 0644 "$log_file"
while sleep 60; do
    uid=$(stat -c %u "/data/data/$package" 2>/dev/null) || uid=
    if [ -n "$uid" ]; then
        pids=$(pidof "$package")
        pid=${pids%% *}
        if [ -z "$pid" ]; then
            restart_ims "IMS process is missing"
        elif state=$(ipv6_socket_state "$uid" "$pid" 2>/dev/null); then
            case "$state" in
                stale) restart_ims "IMS UDP socket has a stale IPv6 address" ;;
                bound) unbound_checks=0 ;;
                unbound)
                    unbound_checks=$((unbound_checks + 1))
                    if [ "$unbound_checks" -ge 5 ]; then
                        restart_ims "IMS has no bound IPv6 UDP socket after five checks"
                    fi
                    ;;
            esac
        else
            unbound_checks=0
        fi
    else
        unbound_checks=0
    fi
done
