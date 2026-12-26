#!/system/bin/sh
# Remove only the public Full Dock Mode files installed by this project.
# Does not delete private v1.3 scripts. Restores settings this install changed
# only when the current value is still the value HomeStation wrote.

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"
SNAP=$HS_PUB/settings-before.txt

owned_public_service() {
    target=$1
    [ -f "$target" ] || return 1
    grep -q "homestation-public" "$target" 2>/dev/null || grep -q "dev.homestation.dashboard" "$target" 2>/dev/null
}

for public_file in \
    "$HS_ADB/service.d/homestation-public-watchdog.sh" \
    "$HS_ADB/service.d/homestation-public-dock.sh"
do
    if owned_public_service "$public_file"; then
        rm -f "$public_file"
    fi
done

if [ -d "$HS_PUB/scripts" ]; then
    rm -f "$HS_PUB/scripts/91-hs-kiosk.sh" \
        "$HS_PUB/scripts/92-hs-charge-limit.sh" \
        "$HS_PUB/scripts/93-hs-audio-route.sh"
fi
rm -f "$HS_PUB/hs-env.sh" "$HS_PUB/hs.conf" \
    "$HS_PUB/charge-limit.on" "$HS_PUB/charge-limit.off" \
    "$HS_PUB/boot-attach.id" "$HS_PUB/kiosk-attach.id"

restore_setting() {
    namespace=$1
    key=$2
    wrote=$3
    original=$4
    current=$(settings get "$namespace" "$key" 2>/dev/null)
    if [ "$current" = "$wrote" ]; then
        if [ "$original" = "null" ] || [ -z "$original" ]; then
            settings delete "$namespace" "$key" >/dev/null 2>&1 || settings put "$namespace" "$key" "$original"
        else
            settings put "$namespace" "$key" "$original"
        fi
    fi
}

if [ -f "$SNAP" ]; then
    peak_refresh_rate=""
    min_refresh_rate=""
    force_desktop_mode_on_external_displays=""
    force_resizable_activities=""
    stay_on_while_plugged_in=""
    enabled_accessibility_services=""
    accessibility_enabled=""
    while IFS='=' read -r snap_key snap_val; do
        case "$snap_key" in
            peak_refresh_rate) peak_refresh_rate=$snap_val ;;
            min_refresh_rate) min_refresh_rate=$snap_val ;;
            force_desktop_mode_on_external_displays) force_desktop_mode_on_external_displays=$snap_val ;;
            force_resizable_activities) force_resizable_activities=$snap_val ;;
            stay_on_while_plugged_in) stay_on_while_plugged_in=$snap_val ;;
            enabled_accessibility_services) enabled_accessibility_services=$snap_val ;;
            accessibility_enabled) accessibility_enabled=$snap_val ;;
        esac
    done < "$SNAP"

    restore_setting system peak_refresh_rate 60 "$peak_refresh_rate"
    restore_setting system min_refresh_rate 60 "$min_refresh_rate"
    restore_setting global force_desktop_mode_on_external_displays 0 "$force_desktop_mode_on_external_displays"
    restore_setting global force_resizable_activities 1 "$force_resizable_activities"
    restore_setting global stay_on_while_plugged_in 7 "$stay_on_while_plugged_in"

    current_a11y=$(settings get secure enabled_accessibility_services 2>/dev/null)
    remain=""
    oldifs=$IFS
    IFS=':'
    for svc in $current_a11y; do
        case "$svc" in
            ""|null) ;;
            *dev.homestation.dashboard*) ;;
            *)
                if [ -z "$remain" ]; then
                    remain=$svc
                else
                    remain="$remain:$svc"
                fi
                ;;
        esac
    done
    IFS=$oldifs
    if [ "$remain" != "$current_a11y" ]; then
        if [ -z "$remain" ]; then
            settings put secure enabled_accessibility_services ""
        else
            settings put secure enabled_accessibility_services "$remain"
        fi
    fi
    rm -f "$SNAP"
fi

# Resume charging only if this public limiter actually suspended it.
if [ -f "$HS_PUB/charge-owned" ]; then
    bat="${HS_SYS:-}/sys/class/power_supply/battery/input_suspend"
    if [ -e "$bat" ]; then
        echo 0 > "$bat" 2>/dev/null || true
    fi
    rm -f "$HS_PUB/charge-owned"
fi

echo "Public Full Dock files removed. Private v1.3 paths were left untouched."
echo "Reboot to stop any remaining public helper processes."
echo "Install backups, if any, remain under $HS_PUB/backups."
