# SPDX-License-Identifier: Apache-2.0
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/aosp_base_telephony.mk)

TARGET_FWK_SUPPORTS_FULL_VALUEADDS := true
PRODUCT_VENDOR_MOVE_ENABLED := true
TARGET_BOARD_PLATFORM := kalama
# FTS over SPI and the Xiaomi touch interface are the paired kernel modules.
TARGET_KALAMA_TOUCH_MODULES := fts_spi_xiaomi
$(call soong_config_set,qti_thermal,board_sensors,//device/xiaomi/fuxi:fuxi_thermal_sensors)
# The memory controller is mounted on the unified hierarchy.
TARGET_QTI_UNIFIED_MEMORY_CGROUP := true
# No legacy PTT, QVOP, QSEE proxy, eSE proxy, CHRE or modem logging binaries.
TARGET_QTI_LEGACY_AUX_DAEMONS := false
# Keep the vendor pressure response but bound the boosted free-page target.
PRODUCT_SYSTEM_PROPERTIES += ro.lmk.wmark_boost_cap=2
# Require 2 GiB available and 1 GiB clean inactive file cache before deferring.
PRODUCT_SYSTEM_PROPERTIES += ro.lmk.reclaim_guard_kb=2097152
KERNEL_PREBUILT_DIR := device/xiaomi/fuxi-kernel
TARGET_KERNEL_MODULES_PREBUILT := true
TARGET_PROVIDES_GNSS_CONFIG := true
# Connectivity and CarrierConfig are AOSP packages in both editions.
TARGET_USES_AOSP_OVERLAY_TARGETS := true
# Use the same flexible userspace binaries as the other arm64 phones.
# The board kernel and proprietary libraries continue to run at 4 KiB.
PRODUCT_MAX_PAGE_SIZE_SUPPORTED := 16384
PRODUCT_NO_BIONIC_PAGE_SIZE_MACRO := true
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

# Keep software screen decorations in color on the Qualcomm display path.
PRODUCT_SYSTEM_PROPERTIES += debug.sf.preserve_decor_colors=true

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

# The SM8850 CAF stack belongs to the independent pudding product.
PRODUCT_SOURCE_ROOT_DIRS += \
    -device/xiaomi/pudding \
    -device/xiaomi/sm8850-common \
    -vendor/xiaomi/pudding \
    -vendor/xiaomi/sm8850-common \
    -hardware/qcom-caf \
    -vendor/qcom/sm8850 \
    -hardware/xiaomi-telephony \
    -vendor/qcom/opensource/libvmmem \
    -vendor/qcom/opensource/libqspa \
    -vendor/qcom/opensource/interfaces/fm/aidl
