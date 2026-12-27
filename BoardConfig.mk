#
# Copyright (C) 2024 Paranoid Android
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/fuxi

# Inherit from sm8550-common
include device/xiaomi/sm8550-common/BoardConfigCommon.mk

# Keep the SoC runtime variant with the shared system compiler baseline.
TARGET_CPU_VARIANT_RUNTIME := $(TARGET_CPU_VARIANT)
include vendor/cloyuri/config/BoardConfigArm64.mk

# No secondary ABI. Install the standard 64-bit service and its matching init file.
TARGET_DYNAMIC_64_32_MEDIASERVER := false

# Display
TARGET_SCREEN_DENSITY := 420

# HIDL
DEVICE_MANIFEST_FILE += \
    $(DEVICE_PATH)/configs/vintf/manifest_fuxi.xml

# OTA
TARGET_OTA_ASSERT_DEVICE := fuxi

# Properties
TARGET_ODM_PROP += $(DEVICE_PATH)/configs/properties/odm.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/configs/properties/vendor.prop

# Only fuxi selects the stock SM8550 GNSS implementation.
$(call soong_config_set_bool,qcom_gnss,use_prebuilt,true)

# Board-specific app domains, service labels and device node access.
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/private
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/public
$(call soong_config_set,xiaomi_sm8550,ueventd_config,//device/xiaomi/fuxi:fuxi_ueventd_config)
$(call soong_config_set,xiaomi_sm8550,model_headers,//device/xiaomi/fuxi:fuxi_model_headers)

# Stock audio HAL uses the pre-speaker-layout audio_port_config ABI.
$(call soong_config_set_bool,android_hardware_audio,skip_speaker_layout_channel_mask_field,true)

# CLO Qualcomm vendor board configuration.
include device/qcom/common/BoardConfigQcom.mk

# The pinned fuxi bundle contains the complete vendor module set and load order.
BOARD_VENDOR_KERNEL_MODULES := $(filter-out $(KERNEL_MODULES_OUT)/%,$(BOARD_VENDOR_KERNEL_MODULES))
BOARD_VENDOR_KERNEL_MODULES_LOAD := $(notdir $(BOARD_VENDOR_KERNEL_MODULES))

# Device-local ABI adapters are selected only by this board.
$(call soong_config_set,cloyuri_vendor_compat,libbase_sources,//device/xiaomi/sm8550-common:sm8550_libbase_compat)
$(call soong_config_set,cloyuri_vendor_compat,libprocessgroup_sources,//device/xiaomi/sm8550-common:sm8550_libprocessgroup_compat)
$(call soong_config_set,cloyuri_vendor_compat,libdmabufheap_sources,//device/xiaomi/sm8550-common:sm8550_libdmabufheap_compat)
$(call soong_config_set_bool,cloyuri_vendor_compat,binder_trace,true)
$(call soong_config_set,qcom_gnss,prebuilt_impl,//vendor/xiaomi/sm8550-common:android.hardware.gnss-aidl-impl-qti_sm8550)
$(call soong_config_set_bool,qcom_display,use_prebuilt_composer,true)
$(call soong_config_set,qtipower,display_config_interface,vendor.qti.hardware.display.config-V12-ndk)
$(call soong_config_set_bool,qtiwifi,disable_csi,true)

# The vendor audio implementation uses the Qualcomm kernel UAPI headers.
$(call soong_config_set,tinycompress,kernel_headers,qti_kernel_headers)

# Stock Xiaomi audio routing extension uses the Android 14 mixer state ABI.
$(call soong_config_set,cloyuri_vendor_compat,audio_route_source,//device/xiaomi/sm8550-common:sm8550_audio_route_compat)

# Fuxi's pinned kernel needs a bounded early-boot module set. Qualcomm's
# generic fallback adds all vendor_dlkm modules to vendor_boot and recovery.
# Keep late-loaded audio/camera/network modules in vendor_dlkm instead.
fuxi_ramdisk_module_names := $(strip $(file < $(DEVICE_PATH)/configs/kernel/vendor_ramdisk.modules))
fuxi_find_ramdisk_module = $(firstword $(wildcard $(KERNEL_PREBUILT_DIR)/$(1) $(KERNEL_PREBUILT_DIR)/system_dlkm/$(1) $(KERNEL_PREBUILT_DIR)/vendor_dlkm/$(1)))
$(foreach module,$(fuxi_ramdisk_module_names),$(if $(call fuxi_find_ramdisk_module,$(module)),,$(error Missing fuxi vendor ramdisk module: $(module))))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES := $(foreach module,$(fuxi_ramdisk_module_names),$(call fuxi_find_ramdisk_module,$(module)))
BOARD_VENDOR_RAMDISK_KERNEL_MODULES_LOAD := $(strip $(file < $(DEVICE_PATH)/configs/kernel/vendor_ramdisk.load))
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD := $(strip $(file < $(DEVICE_PATH)/configs/kernel/vendor_ramdisk.recovery.load))
