# Shared public Full Dock paths and helpers.
# Default locations stay on-device. Tests may override HS_ADB / HS_PROC / HS_SYS.

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"
HS_PROC="${HS_PROC:-/proc}"
HS_SYS="${HS_SYS:-}"

hs_sleep() {
    if [ "${HS_TEST_FAST:-}" = "1" ]; then
        return 0
    fi
    sleep "$1"
}

hs_starttime() {
    hs_pid=$1
    if [ -f "$HS_PROC/$hs_pid/stat" ]; then
        awk '{print $22}' "$HS_PROC/$hs_pid/stat" 2>/dev/null
    else
        echo 0
    fi
}

hs_pid_alive() {
    hs_pid=$1
    [ -n "$hs_pid" ] || return 1
    if [ -d "$HS_PROC/$hs_pid" ]; then
        return 0
    fi
    kill -0 "$hs_pid" 2>/dev/null
}

hs_cmdline_has() {
    hs_pid=$1
    hs_needle=$2
    if [ -f "$HS_PROC/$hs_pid/cmdline" ]; then
        tr '\0' ' ' < "$HS_PROC/$hs_pid/cmdline" | grep -q "$hs_needle"
        return $?
    fi
    ps -p "$hs_pid" -o command= 2>/dev/null | grep -q "$hs_needle"
}
