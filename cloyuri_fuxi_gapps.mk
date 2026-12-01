# SPDX-License-Identifier: Apache-2.0
CLOYURI_EDITION := GApps
$(call inherit-product, device/xiaomi/fuxi/cloyuri_fuxi.mk)
$(call inherit-product, vendor/cloyuri-gapps/config/minimal.mk)
PRODUCT_NAME := cloyuri_fuxi_gapps
PRODUCT_SYSTEM_NAME := cloyuri_fuxi_gapps
