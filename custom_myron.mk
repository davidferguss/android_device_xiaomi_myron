#
# Copyright (C) 2024 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Boot animation
TARGET_SCREEN_HEIGHT := 2608
TARGET_SCREEN_WIDTH := 1200

# Inherit from products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# MiuiCamera is supplied by the device; omit the common Aperture package.
PRODUCT_NO_CAMERA := true

# Inherit from myron device.
$(call inherit-product, device/xiaomi/myron/device.mk)

# SkylineUI (set before inheriting the common config, which reads it)
SKYLINEUI_BUILD_TYPE := OFFICIAL
SKYLINEUI_MAINTAINER := DavidGF

# Inherit some common PixelOS stuff.
$(call inherit-product, vendor/custom/config/common_full_phone.mk)

## Device identifier
PRODUCT_DEVICE := myron
PRODUCT_NAME := custom_myron
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := 25102RKBEC
PRODUCT_MANUFACTURER := Xiaomi

TARGET_BOOT_ANIMATION_RES := 1080
TARGET_HAS_UDFPS := true

# PixelOS extras
TARGET_ENABLE_BLUR := true
TARGET_SUPPORTS_QUICK_TAP := true

# Some packages from the common are not available yet; do not fail the build on them.
TARGET_DISABLE_EPPE := true

PRODUCT_BUILD_PROP_OVERRIDES += \
    BuildDesc="myron_global-user 17 CP2A.260605.016 OS4.0.4.0.XPMMIXM release-keys" \
    BuildFingerprint=POCO/myron_global/myron:17/CP2A.260605.016/OS4.0.4.0.XPMMIXM:user/release-keys \
    DeviceName=myron \
    DeviceProduct=myron \
    SystemDevice=missi \
    SystemName=missi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi
