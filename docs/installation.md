# Installation

## Level 1 — Browser preview

Local preview: open `demo/index.html` in a browser. Relative paths are used so the folder can live under a future GitHub Pages project path. Add `?lang=en` or `?lang=zh-CN` to force a language.

Online preview: [https://kingtmn.github.io/HomeStation/](https://kingtmn.github.io/HomeStation/)

## Level 2 — Basic Android

1. Build the APK or use a reviewed release artifact. A local build without `HOMESTATION_KEYSTORE` produces a **TESTSIGNED** APK, which is not an official release signature.
2. Sideload it. If `adb install` fails because of storage SELinux context, push to `/data/local/tmp` and `pm install`.
3. Launch HomeStation from the app drawer.
4. Grant notification access only if you want media metadata and controls.
5. Enable the accessibility service only if you want the floating back button.

Basic Mode does not ask for root.

The public app id is `dev.homestation.dashboard`. It will not overwrite the private v1.3 app.

## Level 3 — Full Dock Mode

Requires Magisk (or an equivalent way to run boot scripts as root). This step is optional and never runs by itself.

Public scripts use a separate namespace:

- `/data/adb/service.d/homestation-public-watchdog.sh`
- `/data/adb/service.d/homestation-public-dock.sh`
- `/data/adb/homestation-public/`

If private v1.3 scripts are already present under `/data/adb/service.d/10-hs-watchdog.sh` or `/data/adb/hs-scripts/`, the installer refuses to continue.

1. Copy `scripts/` to the phone, for example `/data/local/tmp/homestation-scripts`.
2. As root, run:

```sh
sh /data/local/tmp/homestation-scripts/install-full-mode.sh --enable-full-mode /data/local/tmp/homestation-scripts
```

3. Optional: set `PANEL_MATCH` in `/data/adb/homestation-public/hs.conf`. The verified monitor reports `H215P`. Leave it empty to accept any extra display that looks real.
4. Reboot with the dock attached.
5. The public boot helper enables the floating-back accessibility service. Review that before installing Full Dock Mode.

The installer records current display and accessibility settings before the first boot change.

Charge limiting is **not** enabled by install. To enable after confirming the node exists:

```sh
ls /sys/class/power_supply/battery/input_suspend
touch /data/adb/homestation-public/charge-limit.on
```

To stop limiting:

```sh
rm /data/adb/homestation-public/charge-limit.on
# emergency:
touch /data/adb/homestation-public/charge-limit.off
```

## Uninstall

- Uninstall the APK from Android settings.
- Run `scripts/uninstall-full-mode.sh` as root. It removes only public Full Dock files.
- Settings are restored only when the current value is still the value HomeStation wrote.
- Uninstall removes only the HomeStation accessibility component and leaves other enabled services in place.
- Charging is resumed only if the public limiter itself suspended charging.
- Private v1.3 paths are left untouched.
- Remove any audio Magisk module you created yourself.

Never leave executable `.bak` files in `/data/adb/service.d`. Magisk will run them.
