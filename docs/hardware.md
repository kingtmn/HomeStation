# Hardware

HomeStation is a phone-plus-dock workstation, not a music-player skin.

## Verified set

- OnePlus 7T
- USB-C dock with HDMI output, USB host ports, and a power input
- 21.5-inch 1920×1080 touch display
- Optional USB DAC

The phone was bought used for CNY 170. Other parts were already on hand or purchased separately.

## Wiring sketch

```
Phone USB-C
  └─ dock
       ├─ HDMI → touch display
       ├─ USB  → display touch controller
       ├─ USB  → optional DAC
       └─ USB-C power
```

Touch and video are separate cables on the verified monitor. After a replug, touch can drop even if HDMI returns.

## Power

The verified dock did not make battery-bypass practical. The phone still uses its battery, with optional charge limiting for always-plugged use. Direct battery removal is unfinished.

## What you must confirm on another phone

- USB-C DisplayPort / HDMI alt-mode actually works
- The ROM can show a second display
- Touch events from the monitor reach that display
