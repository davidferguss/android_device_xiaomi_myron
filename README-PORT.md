# myron (POCO F8 Ultra / Redmi K90 Pro Max): port a LineageOS 24 y PixelOS 17

Ramas `lineage-24.0` (base) y `pixel17` (PixelOS, encima de la base), basadas en el árbol de **xt0032rus**
(rama `inf`, Infinity-X), con referencia a Evolution-X (`cnb`).
Estado: **sin compilar ni probar todavía**.

## Fuente única: global OS4.0.4.0.XPMMIXM

Blobs y firmware van alineados con la ROM **global OS4.0.4.0.XPMMIXM** (antes OS4.0.2.0.XPMMIXM)
(Android 17, kernel 6.12.69). Los vendors se regeneran con `extract-files.py` sobre un dump de esa ROM
(rama `global-os4.0.2` de los repos de vendor).

Excepciones, fijadas con hash en `proprietary-files.txt` (no cambian al regenerar):

| Blobs | Origen | Motivo |
|---|---|---|
| Wi-Fi Display (`wfd*`, `libmm*`) en sm8850-common | otra fuente (ver lista) | ya fijados por xt0032rus |
| MiuiCamera 6.3.006130.8 + libs JNI/postproc (myron-miuicamera) | myron OS3.0.306.0 CN | llevan parches apktool que no aplican a la MiuiCamera global (6.7.000500.0) |

Se quitaron los módulos de cámara `aac_ovx9500_wide_ii` y `aac_s5kjn5_tele_ii`: solo existen en la ROM china.

**Firmware:** la ROM instala el firmware completo de la global **OS4.0.4.0** (todo menos `countrycode`, para que
cada teléfono conserve su región). Sigue con anti_version 1, así que se puede volver a OS4.0.2.0 o anteriores.

## Repos

| Ruta | Repo / rama |
|---|---|
| `device/xiaomi/myron` | este repo, `lineage-24.0` o `pixel17` |
| `device/xiaomi/sm8850-common` | `android_device_xiaomi_sm8850-common`, `lineage-24.0` o `pixel17` |
| `device/xiaomi/myron-miuicamera` | `android_device_xiaomi_myron-miuicamera`, `lineage-24.0` o `pixel17` |
| `vendor/xiaomi/myron` | `xt0032rus/proprietary_vendor_xiaomi_myron` + commits de la global (rama `global-os4.0.2`) |
| `vendor/xiaomi/sm8850-common` | `xt0032rus/proprietary_vendor_xiaomi_sm8850-common` + commits de la global (rama `global-os4.0.2`) |
| `vendor/xiaomi/myron-miuicamera` | `xt0032rus/proprietary_vendor_xiaomi_myron-miuicamera`, `inf` |
| `vendor/lunaris/dolby` | `xt0032rus/vendor_lunaris_dolby`, `lineage-24.0` |
| `hardware/xiaomi` | `xt0032rus/android_hardware_xiaomi`, `inf` (eSIM/EuiccGoogle, goodix_us2, touchfeature) |
| `kernel/platform/kernel-6.12/vendor/xiaomi/sm8850` | `davidferguss/android_kernel_xiaomi_sm8850`, `pixel17` |
| `kernel/platform/kernel-6.12/vendor/xiaomi/sm8850-modules` | `davidferguss/android_kernel_xiaomi_sm8850-modules`, `pixel17` |
| `kernel/platform/kernel-6.12/vendor/xiaomi/sm8850-devicetrees` | `davidferguss/android_kernel_xiaomi_sm8850-devicetrees`, `pixel17` |

Los vendors de xt0032rus usan **git-lfs**: instalar `git-lfs` antes del sync.

`hardware/xiaomi` es distinto del de vili (AOSP-for-vili): **usar un árbol de source aparte para myron**.

## Kernel: 6.12 QGKI desde source (Kleaf)

Sin kernel precompilado (`TARGET_OPT_IN_OSS_KERNEL := true`). Kernel propio en
**`davidferguss/android_kernel_xiaomi_sm8850`** (+ `-devicetrees`, `-modules`), dos ramas:

- **`pixel17`** (este build): base de **xt0032rus** en `vendor/xiaomi/sm8850`, con el revert del
  commit UFS (que solo compila con el GKI de xt) para usar el GKI de AOSP.
- **`lineage-24.0`**: base de **LineageOS** (`android_kernel_qcom_sm8850`) en `vendor/qcom/sm8850`,
  con la capa de myron portada encima.

El GKI (`kernel/platform/kernel-6.12/common`, `android16-6.12-2026-09`) y las herramientas de Kleaf
vienen del manifest `kernel-6.12.xml` de
[lolipuru/kernel-manifest-xm-8850](https://github.com/lolipuru/kernel-manifest-xm-8850)
(copiado a `.repo/local_manifests/`, quitando la `s` suelta de la primera línea).
PixelOS no incluye ese snippet ni procesa `"type": "kernel"` en las dependencias.
Compilado y verificado: `6.12.92-android16-6`, 625 módulos (tfa98xx, focaltech, xiaomi_touch, qts).

Opcional: GKI con KernelSU-Next en `xt0032rus/kernel_platform_kernel-6.12_common`, rama `myron-ksu-next`.

## Compilar

LineageOS 24 (rama `lineage-24.0`):
```
. build/envsetup.sh
lunch lineage_myron-cp2a-userdebug
m bacon
```

PixelOS 17 (rama `pixel17`):
```
. build/envsetup.sh
lunch custom_myron-cp2a-userdebug
m pixelos
```
