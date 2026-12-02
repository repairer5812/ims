#!/system/bin/sh
# SPDX-License-Identifier: GPL-2.0

module_dir=${0%/*}

until [ "$(getprop sys.boot_completed)" = 1 ]; do
    sleep 2
done

cmd phone ims set-ims-service -s 0 -c -f 0,1 me.phh.ims
exec /system/bin/sh "$module_dir/ims-watchdog.sh"
