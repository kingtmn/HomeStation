#!/system/bin/sh
# HomeStation public kiosk helper
# Deploy: /data/adb/homestation-public/scripts/91-hs-kiosk.sh
# One-shot attach when a new external display appears. No force relaunch.
# lastext is updated only after the panel is identified.

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"
[ -f "$HS_PUB/hs-env.sh" ] && . "$HS_PUB/hs-env.sh"

PKG=dev.homestation.dashboard
ACT=dev.homestation.dashboard/.MainActivity
LOGDIR=$HS_PUB/logs
LOG=$LOGDIR/kiosk.log
HB=$LOGDIR/91.hb
CONF=$HS_PUB/hs.conf
PANEL_MATCH=""
[ -f "$CONF" ] && . "$CONF"
mkdir -p "$LOGDIR"

hs_sleep() { [ "${HS_TEST_FAST:-}" = "1" ] && return 0; sleep "$1"; }
hs_starttime() {
    hs_pid=$1
    if [ -f "${HS_PROC:-/proc}/$hs_pid/stat" ]; then
        awk '{print $22}' "${HS_PROC:-/proc}/$hs_pid/stat" 2>/dev/null
    else
        echo 0
    fi
}
hs_pid_alive() {
    hs_pid=$1
    [ -n "$hs_pid" ] || return 1
    if [ -d "${HS_PROC:-/proc}/$hs_pid" ]; then return 0; fi
    kill -0 "$hs_pid" 2>/dev/null
}
hs_cmdline_has() {
    hs_pid=$1
    hs_needle=$2
    if [ -f "${HS_PROC:-/proc}/$hs_pid/cmdline" ]; then
        tr '\0' ' ' < "${HS_PROC:-/proc}/$hs_pid/cmdline" | grep -q "$hs_needle"
        return $?
    fi
    ps -p "$hs_pid" -o command= 2>/dev/null | grep -q "$hs_needle"
}

LOCK=$LOGDIR/91.lock
ST=$(hs_starttime $$)
if ! mkdir "$LOCK" 2>/dev/null; then
    read OPID OST < "$LOCK/pid" 2>/dev/null
    if [ -n "$OPID" ] && hs_pid_alive "$OPID"; then
        CURST=$(hs_starttime "$OPID")
        if [ "$CURST" = "$OST" ] && hs_cmdline_has "$OPID" "91-hs-kiosk"; then
            exit 0
        fi
    fi
    rm -rf "$LOCK"
    mkdir "$LOCK" 2>/dev/null || exit 0
fi
echo "$$ $ST" > "$LOCK/pid"

laststate=""
lastext=""
waitid=""
tick=0
if [ -f "$HS_PUB/kiosk-attach.id" ]; then
    lastext=$(cat "$HS_PUB/kiosk-attach.id" 2>/dev/null)
fi

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

log "kiosk public started pid=$$ match=${PANEL_MATCH:-any-external} lastext=${lastext:-none}"

panel_info() {
    dump=$(timeout 8 dumpsys display 2>/dev/null)
    if [ -n "$PANEL_MATCH" ]; then
        echo "$dump" | grep -F "DisplayDeviceInfo{" | grep -F "$PANEL_MATCH" | head -1
        return
    fi
    display_count=$(echo "$dump" | grep -c 'DisplayDeviceInfo{')
    if [ "${display_count:-0}" -ge 2 ]; then
        echo "$dump" | grep 'DisplayDeviceInfo{' | tail -1
    fi
}

# Test harness may stop the daemon after a bounded number of loops.
loop_limit=${HS_TEST_LOOPS:-0}

while true; do
    touch "$HB"

    ext=""
    for display_id in $(timeout 5 cmd display get-displays -i 2>/dev/null); do
        [ "$display_id" != "0" ] && ext="$display_id"
    done

    if [ -n "$ext" ]; then
        panel=$(panel_info)

        if [ -n "$panel" ]; then
            if [ "$ext" != "$lastext" ]; then
                if [ -n "$lastext" ]; then
                    log "external display changed: $lastext -> $ext"
                else
                    log "external display up: id=$ext"
                fi
                log "attach -> launch once on $ext"
                am start --display "$ext" --windowingMode 1 -n "$ACT" >/dev/null 2>&1
                echo "$ext" > "$HS_PUB/kiosk-attach.id"
                lastext="$ext"
                waitid=""
            fi
        elif [ "$ext" != "$lastext" ]; then
            if [ "$ext" != "$waitid" ]; then
                log "ext=$ext but panel not identified yet, wait"
                waitid="$ext"
            fi
        fi

        dsc=$(timeout 8 wm density -d "$ext" 2>/dev/null)
        case "$dsc" in
            *Override*)
                log "density override on $ext -> reset"
                timeout 8 wm density reset -d "$ext" >/dev/null 2>&1
                ;;
        esac

        panel_state=$(echo "$panel" | grep -oE 'state (ON|OFF|DOZE|DOZE_SUSPEND|UNKNOWN)' | head -1 | awk '{print $2}')
        if [ "$panel_state" = "OFF" ] && [ "$laststate" != "OFF" ]; then
            log "WARN panel state=OFF on $ext"
        fi
        laststate="$panel_state"
    else
        if [ -n "$lastext" ]; then
            log "external display gone (was id=$lastext)"
            lastext=""
        fi
        waitid=""
        laststate=""
        rm -f "$HS_PUB/kiosk-attach.id"
    fi

    tick=$((tick+1))
    if [ $((tick % 12)) -eq 0 ]; then
        setting_val=$(timeout 5 settings get global force_resizable_activities 2>/dev/null)
        if [ "$setting_val" != "1" ]; then
            timeout 5 settings put global force_resizable_activities 1 >/dev/null 2>&1
            log "settings drift: force_resizable_activities=$setting_val -> 1"
        fi
        setting_val=$(timeout 5 settings get global force_desktop_mode_on_external_displays 2>/dev/null)
        if [ "$setting_val" != "0" ]; then
            timeout 5 settings put global force_desktop_mode_on_external_displays 0 >/dev/null 2>&1
            log "settings drift: force_desktop_mode=$setting_val -> 0"
        fi
        setting_val=$(timeout 5 settings get global stay_on_while_plugged_in 2>/dev/null)
        if [ "$setting_val" != "7" ] && [ "$setting_val" != "15" ]; then
            timeout 5 settings put global stay_on_while_plugged_in 7 >/dev/null 2>&1
            log "settings drift: stay_on=$setting_val -> 7"
        fi
        setting_val=$(timeout 5 settings get system peak_refresh_rate 2>/dev/null)
        if [ "$setting_val" != "60" ]; then
            timeout 5 settings put system peak_refresh_rate 60 >/dev/null 2>&1
            log "settings drift: peak_refresh=$setting_val -> 60"
        fi
        setting_val=$(timeout 5 settings get system min_refresh_rate 2>/dev/null)
        case "$setting_val" in
            60|60.0) ;;
            *)
                timeout 5 settings put system min_refresh_rate 60 >/dev/null 2>&1
                log "settings drift: min_refresh=$setting_val -> 60"
                ;;
        esac
        log_lines=$(wc -l < "$LOG" 2>/dev/null)
        if [ "${log_lines:-0}" -gt 800 ]; then
            tail -n 400 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
        fi
    fi

    if [ "$loop_limit" -gt 0 ] && [ "$tick" -ge "$loop_limit" ]; then
        log "test loop limit reached"
        exit 0
    fi

    hs_sleep 5
done
