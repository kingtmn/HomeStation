#!/system/bin/sh
# Optional public Full Dock Mode installer.
# Refuses to run unless the user explicitly passes --enable-full-mode.
# Never overwrites a private v1.3 deployment or an existing public install.

set -e

HS_ADB="${HS_ADB:-/data/adb}"
HS_PUB="${HS_PUB:-$HS_ADB/homestation-public}"

if [ "${1:-}" != "--enable-full-mode" ]; then
    echo "Full Dock Mode is optional and must be chosen explicitly."
    echo "Usage: install-full-mode.sh --enable-full-mode [scripts-dir]"
    exit 2
fi

SRC=${2:-/data/local/tmp/homestation-scripts}

private_hit=0
for private_file in \
    "$HS_ADB/service.d/10-hs-watchdog.sh" \
    "$HS_ADB/service.d/90-dock-desktop.sh" \
    "$HS_ADB/hs-scripts/91-hs-kiosk.sh" \
    "$HS_ADB/hs-scripts/92-hs-charge-limit.sh" \
    "$HS_ADB/hs-scripts/93-hs-audio-route.sh" \
    "$HS_ADB/hs-scripts/hs.conf"
do
    if [ -f "$private_file" ]; then
        echo "Existing HomeStation deployment detected: $private_file"
        private_hit=1
    fi
done
if [ "$private_hit" = "1" ]; then
    echo "Refusing to install. Public Full Mode uses a separate namespace and will not overwrite private scripts."
    echo "Remove or migrate the existing deployment yourself, then rerun with --enable-full-mode."
    exit 3
fi

if [ -f "$HS_ADB/service.d/homestation-public-watchdog.sh" ] || [ -d "$HS_PUB/scripts" ]; then
    echo "Public Full Mode is already installed. Uninstall it first; this installer will not overwrite files."
    exit 4
fi

if [ ! -f "$SRC/service.d/10-hs-watchdog.sh" ] || [ ! -f "$SRC/hs-env.sh" ]; then
    echo "Script source not found: $SRC"
    exit 5
fi

mkdir -p "$HS_ADB/service.d" "$HS_PUB/scripts" "$HS_PUB/logs" "$HS_PUB/backups"

stamp=$(date '+%Y%m%d-%H%M%S')
BACKUP_DIR=$HS_PUB/backups/install-$stamp
if [ -e "$BACKUP_DIR" ]; then
    echo "Backup directory already exists, refusing to overwrite: $BACKUP_DIR"
    exit 6
fi
mkdir -p "$BACKUP_DIR"

# Record current settings before any later boot script changes them.
{
    echo "peak_refresh_rate=$(settings get system peak_refresh_rate 2>/dev/null)"
    echo "min_refresh_rate=$(settings get system min_refresh_rate 2>/dev/null)"
    echo "force_desktop_mode_on_external_displays=$(settings get global force_desktop_mode_on_external_displays 2>/dev/null)"
    echo "force_resizable_activities=$(settings get global force_resizable_activities 2>/dev/null)"
    echo "stay_on_while_plugged_in=$(settings get global stay_on_while_plugged_in 2>/dev/null)"
    echo "enabled_accessibility_services=$(settings get secure enabled_accessibility_services 2>/dev/null)"
    echo "accessibility_enabled=$(settings get secure accessibility_enabled 2>/dev/null)"
} > "$HS_PUB/settings-before.txt"
cp "$HS_PUB/settings-before.txt" "$BACKUP_DIR/settings-before.txt"

cp "$SRC/hs-env.sh" "$HS_PUB/hs-env.sh"
cp "$SRC/service.d/10-hs-watchdog.sh" "$HS_ADB/service.d/homestation-public-watchdog.sh"
cp "$SRC/service.d/90-dock-desktop.sh" "$HS_ADB/service.d/homestation-public-dock.sh"
cp "$SRC/hs-scripts/91-hs-kiosk.sh" "$HS_PUB/scripts/91-hs-kiosk.sh"
cp "$SRC/hs-scripts/92-hs-charge-limit.sh" "$HS_PUB/scripts/92-hs-charge-limit.sh"
cp "$SRC/hs-scripts/93-hs-audio-route.sh" "$HS_PUB/scripts/93-hs-audio-route.sh"
cp "$SRC/hs-scripts/hs.conf.example" "$HS_PUB/hs.conf"

chmod 755 "$HS_ADB/service.d/homestation-public-watchdog.sh" \
    "$HS_ADB/service.d/homestation-public-dock.sh" \
    "$HS_PUB/scripts/91-hs-kiosk.sh" \
    "$HS_PUB/scripts/92-hs-charge-limit.sh" \
    "$HS_PUB/scripts/93-hs-audio-route.sh"
chmod 644 "$HS_PUB/hs-env.sh" "$HS_PUB/hs.conf" "$HS_PUB/settings-before.txt"

echo "Public Full Dock Mode installed into $HS_PUB"
echo "Charge limiting remains off until you create $HS_PUB/charge-limit.on"
echo "Do not leave executable backup copies in $HS_ADB/service.d"
