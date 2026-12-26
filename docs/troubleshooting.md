# Troubleshooting

## Dashboard does not appear on the external display

- Confirm `cmd display get-displays` shows a non-zero id
- If you set `PANEL_MATCH`, confirm that string appears in `dumpsys display`
- Phantom ids during unplug are ignored until a real panel is identified

## Dashboard appears as a small window

Some ROMs put touch-capable external displays into desktop/freeform mode. Replug or reboot. HomeStation does not kill SystemUI as a normal recovery path.

## Floating button missing

Enable the HomeStation accessibility service. Full Dock scripts try to keep it enabled after boot.

## No media info

Grant notification access. Start playback in a player that publishes a MediaSession. Not every app exposes complete controls.

## Weather stays blank

Set a city in Settings. A failed network request shows cache or “unavailable”, never a fake live reading.

## USB DAC silent

On the verified OnePlus 7T this was an audio-policy problem, not something script 93 repairs. See [audio/README.md](../audio/README.md). Do not copy that patch onto another model by default.

## Charge limit does nothing

The feature is off until `/data/adb/homestation-public/charge-limit.on` exists. The device also needs `/sys/class/power_supply/battery/input_suspend`.

## Phone jumps back to the dashboard

That usually means an old force-relaunch script or an executable backup is still running. Count processes and inspect `/data/adb/service.d` and `/data/adb/homestation-public`. Public backups belong under `/data/adb/homestation-public/backups` with mode 644.
