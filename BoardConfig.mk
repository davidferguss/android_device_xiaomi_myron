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

# Novatek D2 (VisDisplay)
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += $(DEVICE_PATH)/novatek/sepolicy/public
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/novatek/sepolicy/private
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/novatek/sepolicy/vendor

# Sepolicy
SYSTEM_EXT_PUBLIC_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/public
SYSTEM_EXT_PRIVATE_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/private
BOARD_VENDOR_SEPOLICY_DIRS += $(DEVICE_PATH)/sepolicy/vendor
include $(DEVICE_PATH)/powerinsight/sepolicy/SEPolicy.mk
DEVICE_FRAMEWORK_COMPATIBILITY_MATRIX_FILE += $(DEVICE_PATH)/novatek/vintf/compatibility_matrix.novatek.xml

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
# The anti-rollback version lives in xbl_config.img. Pin the image here, not in
# vendor/: re-extracting the blobs wipes any extra file in there. Before
# changing the hash, check that the new firmware still has anti_version 1.
MYRON_XBL_CONFIG_SHA1 := b33b6c39e9981f48d351637978037decf78834a5
ifneq ($(firstword $(shell sha1sum vendor/xiaomi/myron/radio/xbl_config.img 2>/dev/null)),$(MYRON_XBL_CONFIG_SHA1))
$(error myron: unknown xbl_config.img, check its anti_version and update MYRON_XBL_CONFIG_SHA1)
endif
# Dolby Atmos
include vendor/lunaris/dolby/BoardConfigDolby.mk
