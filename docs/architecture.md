# Architecture

HomeStation has three runtime layers.

## Dashboard app

`dev.homestation.dashboard` is a WebView shell:

- `MainActivity` loads local assets and exposes a narrow JavaScript bridge
- `BubbleA11y` hosts the floating back button on an accessibility overlay
- `NLService` exists only so MediaSession APIs can be used after notification access is granted

The bridge can launch a validated package, list launcher apps, read/write private config, and talk to the current media session. It does not offer a generic shell.

Root fallbacks run only if `su` is available. Basic Mode stays usable without them.

The window's current display id is checked at launch time. If that display is gone, the app falls back to the default display.

## Magisk scripts

| Repo file | Device path | Role |
|---|---|---|
| `service.d/10-hs-watchdog.sh` | `/data/adb/service.d/homestation-public-watchdog.sh` | Starts and watches public helpers |
| `service.d/90-dock-desktop.sh` | `/data/adb/service.d/homestation-public-dock.sh` | Bounded boot setup for display and system settings; does not launch the dashboard |
| `hs-scripts/91-hs-kiosk.sh` | `/data/adb/homestation-public/scripts/91-hs-kiosk.sh` | Sole automatic launcher: one-shot attach on a newly identified external panel |
| `hs-scripts/92-hs-charge-limit.sh` | `/data/adb/homestation-public/scripts/92-hs-charge-limit.sh` | Optional charge window; idle unless enabled |
| `hs-scripts/93-hs-audio-route.sh` | `/data/adb/homestation-public/scripts/93-hs-audio-route.sh` | Read-only audio observer |

Public Full Dock Mode does not reuse the private v1.3 script paths.

Helpers use a pid + starttime lock. Watchdog restarts a helper if its heartbeat goes stale.

The dashboard is launched once when a real external display appears. User exit is respected. Inner-screen brightness is left alone.

## Audio

On the verified OnePlus 7T, sound through a USB DAC needed an audio-policy overlay. Script 93 does not apply that overlay.

## Config and privacy

User city, shortcuts, language, and units stay in app-private storage, or in browser local storage for the demo. Nothing is uploaded by HomeStation itself. Weather requests go to Open-Meteo only after a city is configured.
