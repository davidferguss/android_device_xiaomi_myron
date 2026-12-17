#
# Copyright (C) 2025 kenway214
# SPDX-License-Identifier: Apache-2.0
#

# GameBar app
PRODUCT_PACKAGES += \
    GameBar

# GameBar init rc
PRODUCT_PACKAGES += \
    init.gamebar.rc

# Gamebar sepolicy
include device/xiaomi/myron/gamebar/sepolicy/SEPolicy.mk

# Bypass charging trigger (sys.gamebar.charge_bypass)
PRODUCT_PACKAGES += \
    init.gamebar.bypass.rc
