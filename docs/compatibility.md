# Compatibility

## Verified

- OnePlus 7T + LineageOS 24 / Android 17 + Magisk
- 21.5-inch 1080p touch display through a USB-C dock
- USB DAC case: Topping DX3 Pro+, after a device-specific audio policy overlay

The private daily driver is v1.3. Public v1.4.0 is a sanitized rebuild. It has been compiled and checked on a Mac, not reinstalled on that phone. Long-term hardware claims apply to the private build, not automatically to every public-tree change.

## Expected to vary

- Other phones in Basic Mode
- Other external monitors (`PANEL_MATCH` may need editing)
- Other USB DACs
- Media controls, which depend on each player
- Charge limiting, which depends on kernel power-supply nodes

## Not guaranteed

- USB-C video output on every phone
- Hot-plug always returning to fullscreen
- Every Android music app exposing seek, skip, or artwork
- HDMI audio after the OnePlus 7T DAC patch

Root is not required for the dashboard, weather, shortcuts, or basic media controls.
