#!/system/bin/sh
# HomeStation public audio observer
# Deploy: /data/adb/homestation-public/scripts/93-hs-audio-route.sh
# Read-only. Does not change audio routing.

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"
[ -f "$HS_PUB/hs-env.sh" ] && . "$HS_PUB/hs-env.sh"

CONF=$HS_PUB/hs.conf
DAC_USB_KEY="DX3"
DAC_CARD_ID="Pro"
[ -f "$CONF" ] && . "$CONF"

LOGDIR=$HS_PUB/logs
LOG=$LOGDIR/audio.log
HB=$LOGDIR/93.hb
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

LOCK=$LOGDIR/93.lock
ST=$(hs_starttime $$)
if ! mkdir "$LOCK" 2>/dev/null; then
    read OPID OST < "$LOCK/pid" 2>/dev/null
    if [ -n "$OPID" ] && hs_pid_alive "$OPID"; then
        CURST=$(hs_starttime "$OPID")
        if [ "$CURST" = "$OST" ] && hs_cmdline_has "$OPID" "93-hs-audio"; then
            exit 0
        fi
    fi
    rm -rf "$LOCK"
    mkdir "$LOCK" 2>/dev/null || exit 0
fi
echo "$$ $ST" > "$LOCK/pid"

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

log "audio-observe public started pid=$$ (no action)"

last=""
while true; do
    touch "$HB"

    card=""
    for card_id_file in "${HS_SYS:-}"/proc/asound/card*/id; do
        if [ "$(cat "$card_id_file" 2>/dev/null)" = "$DAC_CARD_ID" ]; then
            card=$(echo "$card_id_file" | sed 's#.*/card##; s#/id##')
        fi
    done

    pcm="-"
    [ -n "$card" ] && pcm=$(head -1 "${HS_SYS:-}/proc/asound/card$card/pcm0p/sub0/status" 2>/dev/null | sed 's/state: //')

    alt="-"
    urb="-"
    for usb_dev in "${HS_SYS:-}"/sys/bus/usb/devices/*/; do
        product=$(cat "${usb_dev}product" 2>/dev/null)
        case "$product" in
            *"$DAC_USB_KEY"*)
                dev=${usb_dev%/}
                alt=$(cat "${dev}:1.0/bAlternateSetting" 2>/dev/null | tr -d ' \n')
                urb=$(cat "${usb_dev}urbnum" 2>/dev/null)
                ;;
        esac
    done

    typec=$(cat "${HS_SYS:-}/sys/class/power_supply/usb/typec_mode" 2>/dev/null | tr ' ' '_')

    cur="card=$card pcm=$pcm alt=$alt urb=$urb typec=$typec"
    if [ "$cur" != "$last" ]; then
        log "$cur"
        last="$cur"
    fi

    log_lines=$(wc -l < "$LOG" 2>/dev/null)
    if [ "${log_lines:-0}" -gt 800 ]; then
        tail -n 400 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
    fi
    hs_sleep 10
done
