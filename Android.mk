#
# Copyright (C) 2024 Paranoid Android
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

ifneq ($(filter fuxi,$(TARGET_DEVICE)),)

# The legacy vendor property generator reads the build number at execution time.
$(TARGET_OUT_VENDOR)/build.prop: $(SOONG_OUT_DIR)/build_number.txt

include $(call all-makefiles-under,$(LOCAL_PATH))

endif
