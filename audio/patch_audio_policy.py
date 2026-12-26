#!/usr/bin/env python3
"""Patch a device-owned audio_policy_configuration.xml for the verified
OnePlus 7T + USB DAC case. This is not a universal Android patch.

Usage:
  python3 patch_audio_policy.py orig.xml patched.xml
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

MIX_NEW = """
                <mixPort name="usb_device output" role="source">
                    <profile name="" format="AUDIO_FORMAT_PCM_16_BIT"
                             samplingRates="44100,48000,88200,96000,176400,192000" channelMasks="AUDIO_CHANNEL_OUT_STEREO"/>
                    <profile name="" format="AUDIO_FORMAT_PCM_32_BIT"
                             samplingRates="44100,48000,88200,96000,176400,192000" channelMasks="AUDIO_CHANNEL_OUT_STEREO"/>
                </mixPort>
"""

DEV_NEW = """
                <devicePort tagName="USB Device Out" type="AUDIO_DEVICE_OUT_USB_DEVICE" role="sink">
                    <profile name="" format="AUDIO_FORMAT_PCM_16_BIT"
                             samplingRates="44100,48000,88200,96000,176400,192000" channelMasks="AUDIO_CHANNEL_OUT_STEREO"/>
                    <profile name="" format="AUDIO_FORMAT_PCM_32_BIT"
                             samplingRates="44100,48000,88200,96000,176400,192000" channelMasks="AUDIO_CHANNEL_OUT_STEREO"/>
                </devicePort>
                <devicePort tagName="USB Headset Out" type="AUDIO_DEVICE_OUT_USB_HEADSET" role="sink">
                    <profile name="" format="AUDIO_FORMAT_PCM_16_BIT"
                             samplingRates="44100,48000,88200,96000,176400,192000" channelMasks="AUDIO_CHANNEL_OUT_STEREO"/>
                </devicePort>
"""

ROUTE_NEW = """
                <route type="mix" sink="USB Device Out"
                       sources="usb_device output"/>
                <route type="mix" sink="USB Headset Out"
                       sources="usb_device output"/>
"""


def patch(text: str) -> str:
    text = re.sub(r'(?s)\s*<devicePort tagName="HDMI"[\s\S]*?</devicePort>', "", text)
    text = re.sub(r'(?s)\s*<route type="mix" sink="HDMI"\s+sources="[^"]*"/>', "", text)
    text = re.sub(r'(?s)\s*<devicePort tagName="USB Device Out"[\s\S]*?</devicePort>', "", text)
    text = re.sub(r'(?s)\s*<devicePort tagName="USB Headset Out"[\s\S]*?</devicePort>', "", text)
    text = re.sub(r'(?s)\s*<route type="mix" sink="USB Device Out"\s+sources="[^"]*"/>', "", text)
    text = re.sub(r'(?s)\s*<route type="mix" sink="USB Headset Out"\s+sources="[^"]*"/>', "", text)

    def insert_after(pattern: str, extra: str, src: str) -> str:
        m = re.search(pattern, src, flags=re.S)
        if not m:
            raise SystemExit(f"anchor not found: {pattern}")
        return src[: m.end()] + extra + src[m.end() :]

    text = insert_after(r'(?s)<mixPort name="usb_accessory output"[\s\S]*?</mixPort>', MIX_NEW, text)
    text = insert_after(r'(?s)<devicePort tagName="USB Host Out"[\s\S]*?</devicePort>', DEV_NEW, text)
    text = insert_after(
        r'(?s)<route type="mix" sink="USB Host Out"\s+sources="usb_accessory output"/>',
        ROUTE_NEW,
        text,
    )
    return text


def main() -> None:
    if len(sys.argv) != 3:
        raise SystemExit("usage: patch_audio_policy.py <device-orig.xml> <out.xml>")
    src = Path(sys.argv[1]).read_text(encoding="utf-8")
    out = patch(src)
    Path(sys.argv[2]).write_text(out, encoding="utf-8")
    print("wrote", sys.argv[2])
    print("HDMI leftover:", out.count("HDMI"))
    print("usb_device output:", out.count('mixPort name="usb_device output"'))


if __name__ == "__main__":
    main()
