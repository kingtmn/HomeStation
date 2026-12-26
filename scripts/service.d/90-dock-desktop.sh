#!/system/bin/sh
# HomeStation public boot helper
# Deployed as: /data/adb/service.d/homestation-public-dock.sh
# Initializes display and system settings only. Does not launch the dashboard.
# External-display launch belongs solely to 91-hs-kiosk.sh.

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"
[ -f "$HS_PUB/hs-env.sh" ] && . "$HS_PUB/hs-env.sh"

A11Y=dev.homestation.dashboard/dev.homestation.dashboard.BubbleA11y
CONF=$HS_PUB/hs.conf
PANEL_MATCH=""
[ -f "$CONF" ] && . "$CONF"

hs_sleep() { [ "${HS_TEST_FAST:-}" = "1" ] && return 0; sleep "$1"; }

boot_wait=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$boot_wait" -lt 180 ]; do
    hs_sleep 2
    boot_wait=$((boot_wait+1))
done
hs_sleep 12

mkdir -p "$HS_PUB"
SETTINGS_SNAP=$HS_PUB/settings-before.txt
if [ ! -f "$SETTINGS_SNAP" ]; then
    {
        echo "peak_refresh_rate=$(settings get system peak_refresh_rate 2>/dev/null)"
        echo "min_refresh_rate=$(settings get system min_refresh_rate 2>/dev/null)"
        echo "force_desktop_mode_on_external_displays=$(settings get global force_desktop_mode_on_external_displays 2>/dev/null)"
        echo "force_resizable_activities=$(settings get global force_resizable_activities 2>/dev/null)"
        echo "stay_on_while_plugged_in=$(settings get global stay_on_while_plugged_in 2>/dev/null)"
        echo "enabled_accessibility_services=$(settings get secure enabled_accessibility_services 2>/dev/null)"
        echo "accessibility_enabled=$(settings get secure accessibility_enabled 2>/dev/null)"
    } > "$SETTINGS_SNAP"
fi

settings put system peak_refresh_rate 60
settings put system min_refresh_rate 60
cmd display set-match-content-frame-rate-pref 0

settings put global force_desktop_mode_on_external_displays 0
settings put global force_resizable_activities 1
settings put global stay_on_while_plugged_in 7

CUR=$(settings get secure enabled_accessibility_services)
case "$CUR" in
    *dev.homestation.dashboard*)
        : ;;
    "null"|"")
        settings put secure enabled_accessibility_services "$A11Y" ;;
    *)
        settings put secure enabled_accessibility_services "$CUR:$A11Y" ;;
esac
settings put secure accessibility_enabled 1

panel_ready() {
    dump=$(timeout 8 dumpsys display 2>/dev/null)
    if [ -n "$PANEL_MATCH" ]; then
        echo "$dump" | grep -F "$PANEL_MATCH" >/dev/null 2>&1
        return $?
    fi
    display_count=$(echo "$dump" | grep -c 'DisplayDeviceInfo{')
    [ "${display_count:-0}" -ge 2 ]
}

boot_attempt=0
while [ "$boot_attempt" -lt 12 ]; do
    for display_id in $(cmd display get-displays -i 2>/dev/null); do
        if [ "$display_id" != "0" ]; then
            if panel_ready; then
                cmd display set-user-preferred-display-mode 1920 1080 60 "$display_id" >/dev/null 2>&1
            fi
        fi
    done
    hs_sleep 6
    boot_attempt=$((boot_attempt+1))
done

log -t dock-desktop "boot settings applied (no dashboard launch)"
exit 0
