#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/xiaomi/myron
TARGET_OPT_IN_OSS_KERNEL := true

# Inherit from sm8850-common
include device/xiaomi/sm8850-common/BoardConfigCommon.mk

# Inherit miuicam
include device/xiaomi/myron-miuicamera/BoardConfig.mk

# Display
TARGET_SCREEN_DENSITY := 480

# Device-specific modules
BOARD_VENDOR_KERNEL_MODULES_LOAD += \
    tfa98xx_dlkm.ko \
    focaltech_touch_3683.ko

# The recovery ramdisk must bring up the touch controller before /odm is mounted.
BOARD_VENDOR_RAMDISK_RECOVERY_KERNEL_MODULES_LOAD += \
    xiaomi_touch.ko \
    qts.ko \
    focaltech_touch_3683.ko
BOOT_KERNEL_MODULES += \
    xiaomi_touch.ko \
    qts.ko \
    focaltech_touch_3683.ko

TARGET_ODM_PROP += $(DEVICE_PATH)/configs/properties/odm.prop
TARGET_VENDOR_PROP += $(DEVICE_PATH)/configs/properties/vendor.prop
TARGET_SYSTEM_PROP += $(DEVICE_PATH)/configs/properties/system.prop

# Platform
BOOT_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)
VENDOR_SECURITY_PATCH := $(PLATFORM_SECURITY_PATCH)

# Inherit from the proprietary version
include vendor/xiaomi/myron/BoardConfigVendor.mk

# Firmware anti-rollback guard: the shipped firmware must stay at
# anti_version 1 so users can still go back to any HyperOS release.
MYRON_FIRMWARE_ANTI_VERSION := $(strip $(shell cat vendor/xiaomi/myron/radio/anti_version.txt 2>/dev/null))
ifneq ($(MYRON_FIRMWARE_ANTI_VERSION),1)
$(error myron: vendor/xiaomi/myron/radio/anti_version.txt must be 1, got "$(MYRON_FIRMWARE_ANTI_VERSION)")
endif
# Dolby Atmos
include vendor/lunaris/dolby/BoardConfigDolby.mk
