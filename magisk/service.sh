#!/system/bin/sh
# SPDX-License-Identifier: GPL-2.0

module_dir=${0%/*}

until [ "$(getprop sys.boot_completed)" = 1 ]; do
    sleep 2
done

pm grant me.phh.ims android.permission.READ_PHONE_STATE
pm grant me.phh.ims android.permission.RECORD_AUDIO
settings put global enhanced_4g_mode_enabled 1
cmd phone ims set-ims-service -s 0 -c -f 0,1 me.phh.ims
exec /system/bin/sh "$module_dir/ims-watchdog.sh"
