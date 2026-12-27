# SPDX-License-Identifier: Apache-2.0
include vendor/cloyuri-gapps/config/gapps.mk
$(call inherit-product, vendor/cloyuri-gapps/config/removable-euicc.mk)
$(call inherit-product, device/xiaomi/fuxi/cloyuri_fuxi.mk)
PRODUCT_NAME := cloyuri_fuxi_gapps
PRODUCT_SYSTEM_NAME := cloyuri_fuxi_gapps
