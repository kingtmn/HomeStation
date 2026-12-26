#!/system/bin/sh
# HomeStation public watchdog
# Deployed as: /data/adb/service.d/homestation-public-watchdog.sh
# Watches only the public helper namespace. Does not touch private v1.3 scripts.

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"
[ -f "$HS_PUB/hs-env.sh" ] && . "$HS_PUB/hs-env.sh"

LOGDIR=$HS_PUB/logs
LOG=$LOGDIR/watchdog.log
SCRIPTS=$HS_PUB/scripts
CHARGE_ON=$HS_PUB/charge-limit.on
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

LOCK=$LOGDIR/watchdog.lock
ST=$(hs_starttime $$)
if ! mkdir "$LOCK" 2>/dev/null; then
    read OPID OST < "$LOCK/pid" 2>/dev/null
    if [ -n "$OPID" ] && hs_pid_alive "$OPID"; then
        CURST=$(hs_starttime "$OPID")
        if [ "$CURST" = "$OST" ] && hs_cmdline_has "$OPID" "homestation-public-watchdog"; then
            exit 0
        fi
    fi
    rm -rf "$LOCK"
    mkdir "$LOCK" 2>/dev/null || exit 0
fi
echo "$$ $ST" > "$LOCK/pid"

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

boot_wait=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$boot_wait" -lt 120 ]; do
    hs_sleep 5
    boot_wait=$((boot_wait+1))
done
hs_sleep 15
log "watchdog public started (lock+starttime)"

is_ours() {
    watch_pid=$1
    watch_script=$2
    watch_start=$3
    [ -n "$watch_pid" ] && hs_pid_alive "$watch_pid" || return 1
    cur_start=$(hs_starttime "$watch_pid")
    [ "$cur_start" = "$watch_start" ] || return 1
    hs_cmdline_has "$watch_pid" "homestation-public/scripts/$watch_script" || hs_cmdline_has "$watch_pid" "$watch_script" || return 1
    return 0
}

ensure() {
    helper_name=$1
    helper_script=$2
    helper_stale=$3
    helper_hb=$LOGDIR/$helper_name.hb
    helper_lock=$LOGDIR/$helper_name.lock

    lock_pid=""
    lock_start=""
    read lock_pid lock_start < "$helper_lock/pid" 2>/dev/null

    need_start=0
    if is_ours "$lock_pid" "$helper_script" "$lock_start"; then
        now_ts=$(date +%s)
        hb_mtime=$(stat -c %Y "$helper_hb" 2>/dev/null || stat -f %m "$helper_hb" 2>/dev/null)
        if [ -z "$hb_mtime" ]; then
            touch "$helper_hb"
            hb_mtime=$now_ts
        fi
        hb_age=$((now_ts - hb_mtime))
        if [ "$hb_age" -gt "$helper_stale" ]; then
            log "STALE $helper_script pid=$lock_pid age=${hb_age}s -> kill+restart"
            kill -9 "$lock_pid" 2>/dev/null
            rm -rf "$helper_lock"
            hs_sleep 1
            need_start=1
        fi
    else
        log "DOWN $helper_script (lock=${lock_pid:-none}/${lock_start:-none}) -> start"
        rm -rf "$helper_lock"
        need_start=1
    fi

    if [ "$need_start" = "1" ]; then
        if [ ! -f "$SCRIPTS/$helper_script" ]; then
            log "ERROR missing $SCRIPTS/$helper_script"
            return
        fi
        setsid sh "$SCRIPTS/$helper_script" >/dev/null 2>&1 &
        hs_sleep 3
        new_pid=""
        read new_pid _ < "$helper_lock/pid" 2>/dev/null
        if [ -n "$new_pid" ] && hs_pid_alive "$new_pid"; then
            log "STARTED $helper_script pid=$new_pid"
            touch "$helper_hb"
        else
            log "ERROR start failed $helper_script"
        fi
    fi
}

loop_limit=${HS_TEST_LOOPS:-0}
watch_tick=0
while true; do
    ensure 91 91-hs-kiosk.sh 120
    if [ -f "$CHARGE_ON" ]; then
        ensure 92 92-hs-charge-limit.sh 180
    fi
    ensure 93 93-hs-audio-route.sh 150

    log_lines=$(wc -l < "$LOG" 2>/dev/null)
    if [ "${log_lines:-0}" -gt 800 ]; then
        tail -n 400 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
    fi
    watch_tick=$((watch_tick+1))
    if [ "$loop_limit" -gt 0 ] && [ "$watch_tick" -ge "$loop_limit" ]; then
        exit 0
    fi
    hs_sleep 30
done
