# myron (POCO F8 Ultra Global): notas del port

Rama `skylineui-A17`: SkylineUI 17 (Android 17, sobre PixelOS), basada en el árbol de **xt0032rus**
(rama `inf`, Infinity-X), con referencia a Evolution-X (`cnb`).
Estado: compilado y probado en un POCO F8 Ultra Global. El Redmi K90 Pro Max **no** es compatible.

Para compilar, ver [README.md](README.md#build-skylineui).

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

La lista completa, con rutas y ramas, está en [manifest/myron.xml](manifest/myron.xml). Todos los repos
propios usan la rama `skylineui-A17`. De dónde sale cada uno:

| Ruta | Base |
|---|---|
| `device/xiaomi/*`, `vendor/xiaomi/*` | xt0032rus, con los blobs de la global |
| `vendor/lunaris/dolby` | xt0032rus |
| `hardware/xiaomi` | xt0032rus, `inf` (eSIM/EuiccGoogle, goodix_us2, touchfeature) |
| `device/qcom/sepolicy_vndr/sm8850` | LineageOS, más la excepción de `vendor_vppservice` |
| `kernel/platform/kernel-6.12/vendor/xiaomi/*` | xt0032rus |

Los vendors usan **git-lfs**: instalar `git-lfs` antes del sync.

`hardware/xiaomi` es distinto del de vili (AOSP-for-vili): **usar un árbol de source aparte para myron**.

## Kernel: 6.12 QGKI desde source (Kleaf)

Sin kernel precompilado (`TARGET_OPT_IN_OSS_KERNEL := true`). `android_kernel_xiaomi_sm8850` parte de
**xt0032rus**, con el revert del commit UFS (que solo compila con el GKI de xt) para usar el GKI de AOSP.

El GKI (`kernel/platform/kernel-6.12/common`, `android16-6.12-2026-09`) y las herramientas de Kleaf vienen
de `snippets/kernel-6.12.xml`, que PixelOS trae pero no descarga por defecto. `manifest/myron.xml` lo
incluye y fija las revisiones de `common`, `wonder` y `virtual-device`.
Versión: `6.12.92-android16-6`.

`vendorsetup.sh` aplica los parches de `patches/`. Ahora hay uno: guardar `TPIDR2_EL0` al suspender. Google
ya lo tiene en `android16-6.12-2026-12`, así que sobrará al pasar a esa rama.

Opcional: GKI con KernelSU-Next en `xt0032rus/kernel_platform_kernel-6.12_common`, rama `myron-ksu-next`.
