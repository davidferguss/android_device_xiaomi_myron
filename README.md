Copyright (C) 2026 - The LineageOS Project

Device configuration for POCO F8 Ultra (Global)
===============================================

The POCO F8 Ultra (codenamed _"myron"_) is a high end smartphone from Xiaomi

It was released in November 2025

This tree is for the **global** hardware only, model **25102PCBEG**, on HyperOS Global firmware.

## Supported variants

Variant | Model | Status
:-------|:------|:------
POCO F8 Ultra, Global | 25102PCBEG | Supported and tested
POCO F8 Ultra, EEA (Europe) | 25102PCBEG | Expected to work, not tested
POCO F8 Ultra, Russia | 25102PCBEG | Expected to work, not tested
POCO F8 Ultra, Turkey | 25102PCBEG | Expected to work, not tested
POCO F8 Ultra, Taiwan | 25102PCBEG | Expected to work, not tested
POCO F8 Ultra, Indonesia | 25102PCBEG | Expected to work, not tested
Redmi K90 Pro Max (China) | 25102RKBEC | **Not supported**
Redmi K90 Pro Max, ALSC edition (China) | 25102RK69C | **Not supported**

The regional POCO models share one model number, and the global firmware used here already carries
the properties for all of them except Indonesia, which we could not confirm. The ROM never flashes `countrycode`, so each phone keeps its region.

> [!WARNING]
> Do not install this on a Redmi K90 Pro Max. It has a different battery, camera modules and
> firmware, but it is also called _"myron"_, so **the ZIP will not stop you**. Check the model number
> first.

## Blobs and firmware

Blobs and firmware come from HyperOS Global **OS4.0.4.0.XPMMIXM**. The exceptions are pinned and
noted in `proprietary-files.txt` (see also [README-PORT.md](README-PORT.md)).

[Changelog (English)](CHANGELOG.md) · [Чейнджлог (Русский)](CHANGELOG.ru.md)

## Device specifications

Basic   | Spec Sheet
-------:|:---------------------
CPU     | Octa-core CPU, 2 x up to 4.6 GHz + 6 x up to 3.6 GHz
Chipset | Qualcomm Snapdragon 8 Elite Gen 5 (SM8850), 3 nm
GPU     | Adreno 840
Memory  | 12/16 GB, LPDDR5X
Storage | 256/512 GB, UFS 4.1
Shipped Android Version | Android 16 (Xiaomi HyperOS 3)
Battery | Non-removable 6500 mAh battery, 100 W wired, 50 W wireless, 22.5 W reverse wired charging
Display | 2608 x 1200 pixels, 6.9 inches, up to 120Hz, AMOLED, HDR10+ and Dolby Vision
Camera  | 50 MP main (Light Fusion 950, OIS), 50 MP periscope telephoto (115 mm, OIS), 50 MP ultra-wide angle, 32 MP front

## Device pictures

![POCO F8 Ultra in Denim Blue, front and back](https://i02.appmifile.com/159_operatorx_operatorx_opx/26/11/2025/874e34820d262846ae61911fcfcf1635.png "POCO F8 Ultra")

![POCO F8 Ultra in Denim Blue and Black](https://i02.appmifile.com/mi-com-product/fly-birds/poco-f8-ultra/pc/707afa8da45633e80015a0b98d154121.png?f=webp "Denim Blue and Black")

Denim Blue | Black
:---------:|:----:
![Denim Blue](https://i02.appmifile.com/mi-com-product/fly-birds/poco-f8-ultra/pc/efbfefae44b02df9958d788954b70b4f.png?f=webp "Denim Blue") | ![Black](https://i02.appmifile.com/mi-com-product/fly-birds/poco-f8-ultra/pc/44ac18c72202e9cf733ddffedd198619.png?f=webp "Black")

Pictures: [POCO](https://www.po.co/global/product/poco-f8-ultra/)
