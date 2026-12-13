Device configuration for Xiaomi 13 (fuxi)
=========================================

The Xiaomi 13 is a flagship phone from Xiaomi.

It was released in December 2022.

## Device specifications

Basic   | Spec Sheet
-------:|:-------------------------
SoC     | Qualcomm SM8550-AB Snapdragon 8 Gen 2 (4 nm)
CPU     | Octa-core (1x3.2 GHz Cortex-X3 & 2x2.8 GHz Cortex-A715 & 2x2.8 GHz Cortex-A710 & 3x2.0 GHz Cortex-A510)
GPU     | Adreno 740
Memory  | 128GB 8GB RAM, 256GB 8GB RAM, 256GB 12GB RAM, 512GB 12GB RAM
Shipped Android Version | Android 13
Battery | Li-Po 4500 mAh, non-removable
Display | 1080 x 2400 pixels, 20:9 ratio (~414 ppi density), AMOLED, 120Hz, Dolby Vision, HDR10+, 1200 nits (HBM), 1900 nits (peak)

## Device picture

![fuxi](https://www.giztop.com/media/catalog/product/cache/dc206057cdd42d7e34b9d36e347785ca/p/m/pms_1670745529.40767182.png "fuxi")

## Copyright

```
#
# Copyright (C) 2024 Paranoid Android
#
# SPDX-License-Identifier: Apache-2.0
#
```

## Cloyuri Android 17

Build from the Android root with the matching SM8550 platform and Xiaomi
vendor inputs, including the kernel and module set for fuxi.

```sh
bash build-cloyuri.sh --lunch cloyuri_fuxi_gapps-cp2a-userdebug -- fastbootpackage
```

The device selects touch sampling, display composition and memory-pressure
thresholds. Hotspot controls are shared by Settings. Keep hardware channel
and concurrency limits in the Wi-Fi resource overlays.
