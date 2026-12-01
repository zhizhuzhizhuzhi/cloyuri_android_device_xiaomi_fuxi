#
# Copyright (C) 2024 Paranoid Android
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from sm8550-common
$(call inherit-product, device/xiaomi/sm8550-common/common.mk)

# Get non-open-source specific aspects
$(call inherit-product, vendor/xiaomi/fuxi/fuxi-vendor.mk)

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Kernel-backed platform features for this device.

# Overlays
PRODUCT_PACKAGES += \
    FuxiDolby \
    FuxiFrameworks \
    FuxiGoogleServices \
    FuxiSettings2211133C \
    FuxiSettings2211133G \
    FuxiSettingsProvider \
    FuxiSystemUI \
    FuxiWifiRes \
    FuxiWifiResMainline \

# Standard AIDL face unlock (RGB convenience class).


# OEM workload classification is dispatched by background package/app events.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sysconfig/workloadclassifier.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/sysconfig/workloadclassifier.xml

# Device-specific sleep statistics and ueventd rules (preserves shared rules).
PRODUCT_PACKAGES += \
    android.hardware.power.stats-service.fuxi

# Let games select their frame rate without a system default 60 FPS cap.
PRODUCT_SYSTEM_PROPERTIES += ro.surface_flinger.game_default_frame_rate_override=60

# Disable the default game FPS cap on boot; retain the 60 Hz fallback setting.
PRODUCT_SYSTEM_PROPERTIES += debug.graphics.game_default_frame_rate.disabled=true

# Touch sampling configuration for the existing XiaomiParts service.
PRODUCT_PACKAGES += init.fuxi.touch.rc
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/touch/touch-polling.conf:$(TARGET_COPY_OUT_VENDOR)/etc/touch-polling.conf

# Qualcomm power HAL interaction policy.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/power/power-interaction.conf:$(TARGET_COPY_OUT_VENDOR)/etc/power-interaction.conf

# UVC host capture. Onboard V4L2 nodes are owned by the Qualcomm HAL.
PRODUCT_PACKAGES += android.hardware.camera.provider-V1-external-service
PRODUCT_COPY_FILES += device/xiaomi/fuxi/configs/external_camera_config.xml:$(TARGET_COPY_OUT_VENDOR)/etc/external_camera_config.xml
PRODUCT_COPY_FILES += frameworks/native/data/etc/android.hardware.camera.external.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.external.xml

# Matches the standard USB camera provider offset in external_camera_config.xml.
PRODUCT_SYSTEM_PROPERTIES += ro.camera.external_id_start=200

# Cloyuri security dashboard prototype (isolated test lane).
# Security Center features are integrated into Settings -> Security & privacy

# Stock Xiaomi AGM haptics / vibrator HAL
$(call inherit-product-if-exists, vendor/xiaomi/vibrator/vibrator.mk)
