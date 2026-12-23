
#
# Copyright (C) 2026 The Android Open Source Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from sm8650-common
$(call inherit-product, device/xiaomi/sm8850-common/common.mk)

# Recovery touch processing uses these libraries before vendor is mounted.
PRODUCT_PACKAGES += \
    libbinder.recovery \
    libhardware.recovery

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/rootdir/etc/init.myron.ufs.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.myron.ufs.rc \
    $(LOCAL_PATH)/rootdir/etc/init.recovery.myron.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.myron.rc

# Call miuicamera
$(call inherit-product, device/xiaomi/myron-miuicamera/device.mk)

# Novatek D2 (VisDisplay)
EXTRA_PATH := device/xiaomi/myron
$(call inherit-product, device/xiaomi/myron/novatek/novatek.mk)

# GameBar (with D2 and bypass charging quick actions)
$(call inherit-product, device/xiaomi/myron/gamebar/gamebar.mk)

# Goodix loads the legacy performance client at runtime.
PRODUCT_PACKAGES += libqti-perfd-client

# Device-specific audio routing
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/odm/resourcemanager_canoe_mtp.xml:$(TARGET_COPY_OUT_ODM)/etc/audio/sku_canoe/resourcemanager_canoe_mtp.xml \
    $(LOCAL_PATH)/configs/audio/resourcemanager_canoe_mtp.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/sku_canoe/resourcemanager_canoe_mtp.xml \
    $(LOCAL_PATH)/configs/audio/audio_module_config_primary.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio/audio_module_config_primary.xml \
    $(LOCAL_PATH)/configs/audio/odm/dax-default.xml:$(TARGET_COPY_OUT_ODM)/etc/dolby/dax-default.xml

# Camera
PRODUCT_PACKAGES += \
    android.hardware.graphics.allocator-V1-ndk.vendor \
    vendor.qti.hardware.camera.offlinecamera-V2-ndk.vendor

# Properties
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/properties/odm_CN.prop:$(TARGET_COPY_OUT_ODM)/etc/odm_CN.prop \
    $(LOCAL_PATH)/configs/properties/odm_GL.prop:$(TARGET_COPY_OUT_ODM)/etc/odm_GL.prop

# eUICC
PRODUCT_PACKAGES += \
    XiaomiEuicc \
    XiaomiEsimSwitcherResMyron

PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.telephony.euicc.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.xml \
    frameworks/native/data/etc/android.hardware.telephony.euicc.mep.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.mep.xml

# Sensors
PRODUCT_PACKAGES += \
    sensors.qsh_wrapper \
    sensors.xiaomi.v2 \
    sensor-notifier \
    SensorsTorchMonitor

# USB
PRODUCT_PACKAGES += usb_compositions.conf

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/usb/usb_compositions.conf:$(TARGET_COPY_OUT_ODM)/etc/usb_compositions.conf

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    hardware/qcom-caf/common/libqti-perfd-client \
    $(LOCAL_PATH)

# Overlays
PRODUCT_PACKAGES += \
    FrameworksResMyron \
    LunarisDolbyResMyron \
    NfcOverlayMyron \
    SettingsOverlayMyron \
    SettingsProviderOverlayMyron \
    SystemUIResMyron \
    EuiccResMyron \
    WifiOverlayMyron

# Get non-open-source specific aspects
$(call inherit-product, vendor/xiaomi/myron/myron-vendor.mk)

# Dolby Atmos. Use the hardware DMS from the vendor AIDL service and skip the
# Lunaris legacy HIDL DMS (dmssp@2.0/dms360@2.0), not in the Android 17 FCM.
TARGET_DOLBY_SKIP_LEGACY_DMS := true
$(call inherit-product, vendor/lunaris/dolby/dolby.mk)
