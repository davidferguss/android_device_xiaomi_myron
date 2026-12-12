#
# Copyright (C) 2026 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

PRODUCT_PACKAGES += \
    vendor.novatek.hardware.visdisplaysrv-service \
    vendor.novatek.hardware.visdisplaysrv-V1-ndk \
    vendor.qti.hardware.display.config-V12-ndk.vendor \
    d2_qservice_ctl \
    VisDisplay

# Novatek DQE configs
PRODUCT_COPY_FILES += \
    $(EXTRA_PATH)/novatek/dqe/1280x2772.raw:$(TARGET_COPY_OUT_ODM)/etc/dqe/1280x2772.raw \
    $(EXTRA_PATH)/novatek/dqe/ASICPCC.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/ASICPCC.xml \
    $(EXTRA_PATH)/novatek/dqe/ASICPanel.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/ASICPanel.xml \
    $(EXTRA_PATH)/novatek/dqe/ASICScene.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/ASICScene.xml \
    $(EXTRA_PATH)/novatek/dqe/ICSelfCheckItem.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/ICSelfCheckItem.xml \
    $(EXTRA_PATH)/novatek/dqe/NvtFactoryTest.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/NvtFactoryTest.xml \
    $(EXTRA_PATH)/novatek/dqe/TouchGameInfo.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/TouchGameInfo.xml \
    $(EXTRA_PATH)/novatek/dqe/TouchGameInfo_1472x3200.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/TouchGameInfo_1472x3200.xml \
    $(EXTRA_PATH)/novatek/dqe/TouchGameInfo_1478x3200.xml:$(TARGET_COPY_OUT_ODM)/etc/dqe/TouchGameInfo_1478x3200.xml \
    $(EXTRA_PATH)/novatek/dqe/parameter_config.ini:$(TARGET_COPY_OUT_ODM)/etc/dqe/parameter_config.ini \
    $(EXTRA_PATH)/novatek/dqe/video_parameter_config.ini:$(TARGET_COPY_OUT_ODM)/etc/dqe/video_parameter_config.ini \
    $(EXTRA_PATH)/novatek/dqe/whitelist_app.json:$(TARGET_COPY_OUT_ODM)/etc/dqe/whitelist_app.json

# Novatek firmware
PRODUCT_COPY_FILES += \
    $(EXTRA_PATH)/novatek/firmware/3dlut9_00000001.bin:$(TARGET_COPY_OUT_ODM)/firmware/3dlut9_00000001.bin \
    $(EXTRA_PATH)/novatek/firmware/3dlut9_00000002.bin:$(TARGET_COPY_OUT_ODM)/firmware/3dlut9_00000002.bin \
    $(EXTRA_PATH)/novatek/firmware/3dlut9_00000003.bin:$(TARGET_COPY_OUT_ODM)/firmware/3dlut9_00000003.bin \
    $(EXTRA_PATH)/novatek/firmware/3dlut9_00000004.bin:$(TARGET_COPY_OUT_ODM)/firmware/3dlut9_00000004.bin \
    $(EXTRA_PATH)/novatek/firmware/3dlut9_00000005.bin:$(TARGET_COPY_OUT_ODM)/firmware/3dlut9_00000005.bin \
    $(EXTRA_PATH)/novatek/firmware/3dlut9_00000006.bin:$(TARGET_COPY_OUT_ODM)/firmware/3dlut9_00000006.bin \
    $(EXTRA_PATH)/novatek/firmware/asic_panel.bin:$(TARGET_COPY_OUT_ODM)/firmware/asic_panel.bin \
    $(EXTRA_PATH)/novatek/firmware/asic_pcc.bin:$(TARGET_COPY_OUT_ODM)/firmware/asic_pcc.bin \
    $(EXTRA_PATH)/novatek/firmware/fastboot.bin:$(TARGET_COPY_OUT_ODM)/firmware/fastboot.bin \
    $(EXTRA_PATH)/novatek/firmware/maincode.bin:$(TARGET_COPY_OUT_ODM)/firmware/maincode.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000000.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000000.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000001.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000001.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000002.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000002.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000003.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000003.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000004.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000004.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000005.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000005.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000006.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000006.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000007.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000007.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000008.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000008.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_00000009.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_00000009.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_02000000.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_02000000.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_03000000.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_03000000.bin \
    $(EXTRA_PATH)/novatek/firmware/nn_12000000.bin:$(TARGET_COPY_OUT_ODM)/firmware/nn_12000000.bin \
    $(EXTRA_PATH)/novatek/firmware/paneldata_0x00000032.bin:$(TARGET_COPY_OUT_ODM)/firmware/paneldata_0x00000032.bin \
    $(EXTRA_PATH)/novatek/firmware/paneldata_0x00000036.bin:$(TARGET_COPY_OUT_ODM)/firmware/paneldata_0x00000036.bin \
    $(EXTRA_PATH)/novatek/firmware/paneldata_0x00000042.bin:$(TARGET_COPY_OUT_ODM)/firmware/paneldata_0x00000042.bin \
    $(EXTRA_PATH)/novatek/firmware/paneldata_0x10000032.bin:$(TARGET_COPY_OUT_ODM)/firmware/paneldata_0x10000032.bin \
    $(EXTRA_PATH)/novatek/firmware/pq_00000000.bin:$(TARGET_COPY_OUT_ODM)/firmware/pq_00000000.bin \
    $(EXTRA_PATH)/novatek/firmware/pq_global_00000000.bin:$(TARGET_COPY_OUT_ODM)/firmware/pq_global_00000000.bin

# DualDPU / SDM support
PRODUCT_ODM_PROPERTIES += \
    ro.vendor.display.dualDPU.support=true
