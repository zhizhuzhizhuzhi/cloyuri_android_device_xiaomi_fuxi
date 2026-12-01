# SPDX-License-Identifier: Apache-2.0
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)

TARGET_FWK_SUPPORTS_FULL_VALUEADDS := true
PRODUCT_VENDOR_MOVE_ENABLED := true
TARGET_BOARD_PLATFORM := kalama
KERNEL_PREBUILT_DIR := device/xiaomi/fuxi-kernel
TARGET_KERNEL_MODULES_PREBUILT := true
$(call inherit-product, device/xiaomi/fuxi/device.mk)
TARGET_COMMON_QTI_COMPONENTS := adreno alarm audio av bt display gps init overlay perf telephony usb wfd wlan
TARGET_USE_AIDL_QTI_BT_AUDIO := true
TARGET_USE_AIDL_QTI_HEALTH := true
$(call inherit-product, device/qcom/common/common.mk)
$(call inherit-product, device/qcom/common/cloyuri-telephony.mk)

PRODUCT_BRAND := Xiaomi
PRODUCT_DEVICE := fuxi
PRODUCT_MANUFACTURER := Xiaomi
PRODUCT_MODEL := Xiaomi 13
PRODUCT_NAME := cloyuri_fuxi
PRODUCT_SYSTEM_NAME := cloyuri_fuxi
PRODUCT_SYSTEM_BRAND := Xiaomi
PRODUCT_SYSTEM_MODEL := Xiaomi 13

$(call inherit-product, vendor/cloyuri/config/common.mk)


PRODUCT_PACKAGES += \
    android.hardware.health-service.qti_recovery

# SM8550 firmware provides the standard Wi-Fi HAL and lacks the newer CFR HAL.
PRODUCT_PACKAGES += QtiWifiService

# fuxi uses file-based encryption with KeyMint.
PRODUCT_SOURCE_ROOT_DIRS += -vendor/qcom/opensource/commonsys/cryptfs_hw

# These optional applications require vendor HALs absent from fuxi firmware.
PRODUCT_SOURCE_ROOT_DIRS += \
    -vendor/codeaurora/commonsys/packages/apps/SoundRecorder \
    -vendor/qcom/opensource/commonsys/fm

PRODUCT_SOURCE_ROOT_DIRS += -vendor/qcom/opensource/crosvm-gunyah/qvirtservice/test_client

PRODUCT_SOURCE_ROOT_DIRS += -vendor/qcom/opensource/crosvm-gunyah

PRODUCT_SOURCE_ROOT_DIRS += -vendor/qcom/opensource/core-utils-vendor/qspainterface

# Vendor compatibility libraries are provided for both architectures.
PRODUCT_SOURCE_ROOT_DIRS += -prebuilts/misc/protobuf_vendorcompat

# MiuiCamera is provided via vendor/xiaomi/camera/miuicamera.mk (AOSPA style)

PRODUCT_SOURCE_ROOT_DIRS += vendor/qcom/opensource/commonsys/fm/qcom/fmradio

# Standard CLO Power HAL and the kalama power-hint configuration.
$(call inherit-product, vendor/qcom/opensource/power/power-vendor-product.mk)

# Qualcomm connectivity services load the vendor Wi-Fi client library.
PRODUCT_PACKAGES += libwpa_client
