#!/system/bin/sh
# HomeStation public charge limit
# Deploy: /data/adb/homestation-public/scripts/92-hs-charge-limit.sh
# Disabled by default. Enable with: touch /data/adb/homestation-public/charge-limit.on

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"
[ -f "$HS_PUB/hs-env.sh" ] && . "$HS_PUB/hs-env.sh"

CONF=$HS_PUB/hs.conf
CHARGE_HI=65
CHARGE_LO=55
[ -f "$CONF" ] && . "$CONF"
HI=${CHARGE_HI:-65}
LO=${CHARGE_LO:-55}

BAT="${HS_SYS:-}/sys/class/power_supply/battery"
LOGDIR=$HS_PUB/logs
LOG=$LOGDIR/charge.log
HB=$LOGDIR/92.hb
OFF=$HS_PUB/charge-limit.off
ON=$HS_PUB/charge-limit.on
OWNED=$HS_PUB/charge-owned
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

LOCK=$LOGDIR/92.lock
ST=$(hs_starttime $$)
if ! mkdir "$LOCK" 2>/dev/null; then
    read OPID OST < "$LOCK/pid" 2>/dev/null
    if [ -n "$OPID" ] && hs_pid_alive "$OPID"; then
        CURST=$(hs_starttime "$OPID")
        if [ "$CURST" = "$OST" ] && hs_cmdline_has "$OPID" "92-hs-charge"; then
            exit 0
        fi
    fi
    rm -rf "$LOCK"
    mkdir "$LOCK" 2>/dev/null || exit 0
fi
echo "$$ $ST" > "$LOCK/pid"

log() { echo "$(date '+%m-%d %H:%M:%S') $*" >> "$LOG"; }

if [ ! -e "$BAT/input_suspend" ] || [ ! -e "$BAT/capacity" ]; then
    log "ERROR missing battery nodes; charge limit unsupported on this device"
    while true; do touch "$HB"; hs_sleep 60; done
fi

set_suspend() {
    echo "$1" > "$BAT/input_suspend" 2>/dev/null
    suspend_now=$(cat "$BAT/input_suspend" 2>/dev/null)
    if [ "$suspend_now" = "$1" ]; then
        if [ "$1" = "1" ]; then
            echo 1 > "$OWNED"
        else
            rm -f "$OWNED"
        fi
        return 0
    fi
    return 1
}

while [ "$(getprop sys.boot_completed)" != "1" ]; do hs_sleep 5; done
hs_sleep 20
log "==== start public (HI=$HI LO=$LO pid=$$)"

cap_now=$(cat "$BAT/capacity" 2>/dev/null)
sus_now=$(cat "$BAT/input_suspend" 2>/dev/null)
case "$cap_now" in
  ''|*[!0-9]*) ;;
  *)
    if [ "$sus_now" = "1" ] && [ "$cap_now" -lt "$HI" ] && [ -f "$OWNED" ]; then
      set_suspend 0 && log "startup reconcile cap=$cap_now -> resume charging" || log "ERROR startup reconcile write failed"
    fi
    ;;
esac

while true; do
  touch "$HB"

  if [ ! -f "$ON" ] || [ -f "$OFF" ]; then
    if [ -f "$OWNED" ] && [ "$(cat "$BAT/input_suspend" 2>/dev/null)" = "1" ]; then
      set_suspend 0 && log "limit inactive -> resume charging" || log "ERROR resume write failed"
    fi
    hs_sleep 30
    continue
  fi

  cap=$(cat "$BAT/capacity" 2>/dev/null)
  sus=$(cat "$BAT/input_suspend" 2>/dev/null)

  case "$cap" in
    ''|*[!0-9]*) hs_sleep 20; continue ;;
  esac

  if [ "$sus" = "0" ] && [ "$cap" -ge "$HI" ]; then
    if set_suspend 1; then
      log "cap=$cap >= $HI -> suspend charging"
    else
      log "ERROR suspend write failed cap=$cap"
    fi
  elif [ "$sus" = "1" ] && [ "$cap" -le "$LO" ]; then
    if set_suspend 0; then
      log "cap=$cap <= $LO -> resume charging"
    else
      log "ERROR resume write failed cap=$cap"
    fi
  elif [ "$sus" = "1" ] && [ "$cap" -le 45 ] && [ -f "$OWNED" ]; then
    if set_suspend 0; then
      log "cap=$cap safety floor -> resume charging"
    else
      log "ERROR safety resume write failed"
    fi
  fi

  log_lines=$(wc -l < "$LOG" 2>/dev/null)
  if [ "${log_lines:-0}" -gt 800 ]; then
    tail -n 400 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
  fi

  hs_sleep 20
done
