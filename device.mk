#
# Copyright (C) 2024 Paranoid Android
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from sm8550-common
$(call inherit-product, device/xiaomi/sm8550-common/common.mk)

# Get non-open-source specific aspects
$(call inherit-product, vendor/xiaomi/fuxi/fuxi-vendor.mk)

# Preserve this board's existing persistent-data client authorization.
PRODUCT_SYSTEM_PROPERTIES += ro.cloyuri.hardware.pdb_client=true

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Overlays
PRODUCT_PACKAGES += \
    FuxiDolby \
    FuxiFrameworks \
    FuxiSettings2211133C \
    FuxiSettings2211133G \
    FuxiSettingsProvider \
    FuxiSystemUI \
    FuxiWifiRes

ifneq ($(TARGET_USES_AOSP_OVERLAY_TARGETS),true)
PRODUCT_PACKAGES += FuxiWifiResMainline
endif

# OEM workload classification is dispatched by background package/app events.
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/sysconfig/workloadclassifier.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/sysconfig/workloadclassifier.xml

# Device-specific sleep statistics and ueventd rules (preserves shared rules).
PRODUCT_PACKAGES += \
    android.hardware.power.stats-service.fuxi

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

# This kernel exposes persistent boot records through pstore.
PRODUCT_SYSTEM_PROPERTIES += ro.cloyuri.boot_evidence=1

# Stock Xiaomi AGM haptics / vibrator HAL
$(call inherit-product-if-exists, vendor/xiaomi/vibrator/vibrator.mk)
