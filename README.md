# HomeStation

**Give your old Android phone a second life.**

A $24 used Android phone.  
A 21.5-inch touchscreen.  
A standalone workstation.

The phone cost CNY 170 (roughly US$24). The display, dock, DAC and other peripherals are not included in that $24.

**Local preview:** clone this repo and open [`demo/index.html`](demo/index.html) in a browser.  
**Online preview:** [Browser Demo](https://kingtmn.github.io/HomeStation/)  
[简体中文](README.zh-CN.md)

![Dashboard demo screenshot](docs/images/dashboard-demo.png)

*The image above is a browser demo capture with simulated data. It is not a photo of my desk.*

## What is HomeStation?

HomeStation turns a retired Android phone into a touchscreen dashboard and dock workstation.

Dock it. Use it. Unplug it. It's a phone again.

No PC is required for everyday operation. Your apps. Your dashboard.

I use the original private daily-driver build on my desk. Public v1.4.0 is a generalized, sanitized cut. It is still in device-compatibility retesting.

## Why I built this

I bought a used OnePlus 7T for just CNY 170 (about $24).

I already had a touchscreen lying around, so I wondered how far I could push an old Android flagship.

After flashing LineageOS, fixing USB audio routing, writing a custom dashboard and dealing with a surprising number of Android quirks, I ended up with something I actually use every day.

It started as a toy.  
It earned a permanent spot on my desk.

## Features

- Full-screen dashboard: clock, date, weather, media, shortcuts
- External-display attach when a compatible docked screen appears
- Floating back button for returning to the dashboard
- Media title, artist, artwork, and transport controls when the player exposes a standard Android media session
- Optional Magisk scripts for dock mode, charge limiting, and audio observation
- Browser preview that needs no phone, root, or login

These public-tree features are implemented in source. They are not all claimed as long-term verified on hardware for v1.4.0.

## Hardware setup

Verified daily-driver hardware for the private build:

| Part | What was used |
|---|---|
| Phone | OnePlus 7T (1+7T), Snapdragon 855+, 8 GB / 256 GB |
| System | LineageOS 24 / Android 17, Magisk |
| Dock | USB-C dock with HDMI, USB, and power |
| Display | 21.5" 1920×1080 touch monitor |
| DAC | Topping DX3 Pro+ (optional) |

A wired external display needs a phone that can actually output video over USB-C. Many phones cannot.

## Quick start

1. Open [`demo/index.html`](demo/index.html) locally. No install required.
2. Build or sideload the Android app. See [docs/installation.md](docs/installation.md).
3. Open HomeStation from the launcher. This is Basic Mode.
4. Full Dock Mode is optional and must be installed explicitly. Charge limiting stays off until you enable it.

## Basic mode vs Full mode

| Level | What you need | What you get |
|---|---|---|
| 1. Browser preview | Any modern browser | Layout, demo media, shortcut editing |
| 2. Basic Android | Compatible Android phone, no root | Dashboard, weather after you set a city, app shortcuts, media controls after permission |
| 3. Full Dock | Root, Magisk, USB-C video, dock | Auto external display, watchdog scripts, optional charge limit, optional DAC notes |

If a feature needs hardware or a permission, HomeStation says so. It does not pretend to succeed.

## Customize your apps

Long-press a shortcut, or tap Edit. You can pick any installed launchable app, rename it, reorder it, remove it, or restore defaults.

HomeStation does not ship third-party APKs and does not require a specific music or chat app.

## Build from source

Need JDK 17 and Android SDK with `platforms;android-36` and a recent `build-tools`.

```bash
export ANDROID_HOME="$HOME/Library/Android/sdk"   # or your SDK path
export JAVA_HOME="/path/to/jdk-17"
./app/build.sh
```

Windows:

```powershell
$env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk"
.\app\build.ps1
```

The public package name is `dev.homestation.dashboard`, version `1.4.0`.

## Compatibility

My daily use so far is on one OnePlus 7T, running the private v1.3 build. Public v1.4.0 still needs a fresh device pass. Other phones may work in Basic Mode if they can run the APK. Dock features depend on video output, ROM behavior, and root.

See [docs/compatibility.md](docs/compatibility.md).

## Known limitations

- External display hot-plug can occasionally land in a small freeform window. Replug or reboot.
- Not every app supports an external display or complete media controls.
- The USB DAC policy patch is OnePlus 7T-specific.
- Battery-bypass / direct power is not done.
- Charge limiting depends on a writable `input_suspend` node and is off by default.
- Public v1.4.0 has not been reinstalled on my daily phone.

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md).

## Roadmap

- Device retest of public v1.4.0
- More device reports
- Cleaner hot-plug recovery without killing SystemUI
- Optional signed release builds after review

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Original HomeStation code is MIT. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
