# USB DAC audio policy notes

This folder documents a **verified OnePlus 7T case**. It is not a generic Android audio fix.

## What actually restored sound

On the author's OnePlus 7T running LineageOS 24, HDMI audio ports competed with a USB DAC. A Magisk overlay of `audio_policy_configuration.xml` did three things:

1. Removed the HDMI audio device port and route, so a speaker-less monitor would not steal media routing.
2. Removed USB output ports from the `primary` module, which on this device tried an offload path that never opened the USB ALSA card.
3. Re-declared USB output ports and routes in the `usb` module so AudioPolicy used the standard USB HAL / ALSA write path.

`scripts/hs-scripts/93-hs-audio-route.sh` only **observes** card state. It does not repair routing.

## What this repository does not ship

- A complete Magisk module zip
- Vendor `audio_policy_configuration.xml` dumps from the author's phone
- A claim that other phones need or tolerate the same edit

Those XML files come from the device/vendor and may include third-party notices. Redistributing a full dump is unnecessary: patch **your own** extracted file.

## Reproduce on a similar OnePlus 7T setup

1. Copy the current policy from the device, for example:
   - `/vendor/etc/audio_policy_configuration.xml`
   - or the path your ROM actually uses (`find /vendor /odm -name audio_policy_configuration.xml`)
2. Keep an unmodified backup.
3. Run:

```bash
python3 audio/patch_audio_policy.py audio_policy_configuration.xml audio_policy_configuration.patched.xml
```

4. Inspect the result. Confirm HDMI ports are gone and `usb_device output` exists.
5. Install through a Magisk module that overlays only that file. Do not apply the patched file to a different model.
6. Reboot and verify:
   - USB DAC enumerates
   - `/proc/asound/card*/pcm0p/sub0/status` can reach `RUNNING`
   - media is audible on the DAC

## Rollback

Remove the Magisk module and reboot. Restore the unmodified policy if you copied it by hand.

## Side effect

HDMI audio is disabled by this patch. Monitor speakers will stay silent.
