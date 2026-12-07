# myron (Redmi K90 Pro Max / POCO F8 Ultra): port a LineageOS 24 y PixelOS 17

Ramas `lineage-24.0` (base) y `pixel17` (PixelOS, encima de la base), basadas en el árbol de **xt0032rus** (rama `inf`, Infinity-X), con referencia a
Evolution-X (`cnb`). Estado: **sin compilar ni probar todavía**.

## Repos

| Ruta | Repo / rama |
|---|---|
| `device/xiaomi/myron` | este repo, `lineage-24.0` o `pixel17` |
| `device/xiaomi/sm8850-common` | `android_device_xiaomi_sm8850-common`, `lineage-24.0` o `pixel17` |
| `device/xiaomi/myron-miuicamera` | `android_device_xiaomi_myron-miuicamera`, `lineage-24.0` o `pixel17` |
| `vendor/xiaomi/myron` | `xt0032rus/proprietary_vendor_xiaomi_myron`, `inf` |
| `vendor/xiaomi/sm8850-common` | `xt0032rus/proprietary_vendor_xiaomi_sm8850-common`, `inf` |
| `vendor/xiaomi/myron-miuicamera` | `xt0032rus/proprietary_vendor_xiaomi_myron-miuicamera`, `inf` |
| `vendor/lunaris/dolby` | `xt0032rus/vendor_lunaris_dolby`, `lineage-24.0` |
| `hardware/xiaomi` | `xt0032rus/android_hardware_xiaomi`, `inf` (eSIM, goodix_us2, touchfeature de myron) |
| `kernel/xiaomi/myron-prebuilt` | `xt0032rus/android_kernel_xiaomi_myron-prebuilt`, `inf` |

Los vendors de xt0032rus usan **git-lfs** (`.apk`, `.so`, `.jar`): instalar `git-lfs` antes del sync.

`hardware/xiaomi` es distinto del de vili (AOSP-for-vili): **usar un árbol de source aparte para
myron** o cambiar el repo antes de cada compilación.

Opcional: `device/qcom/sepolicy_vndr/sm8850` de `xt0032rus/android_device_qcom_sepolicy_vndr`
(`lineage-24.0-caf-sm8850`) añade una regla para `vppservice` → `vendor_qdsp_device`.

## Kernel

- **Por defecto: prebuilt** (`kernel/xiaomi/myron-prebuilt`, 6.12.23-android16-5). El recovery no
  tiene táctil (el prebuilt no trae `qts.ko`).
- **Desde source (Kleaf):** `TARGET_OPT_IN_OSS_KERNEL=true m bacon` (Lineage) o `m pixelos` (PixelOS)`. Requiere:
  - `repo init -g default,kernel-platform-612` + `repo sync` (≈50 repos en `kernel/platform/kernel-6.12`).
  - Kernel msm en `kernel/platform/kernel-6.12/vendor/xiaomi/sm8850`
    (`xt0032rus/android_kernel_xiaomi_sm8850`, `lineage-24.0`).
  - Módulos y devicetrees: `xt0032rus/android_kernel_xiaomi_sm8850-modules` y
    `…-devicetrees` (`lineage-24.0`). **Ruta por confirmar** con el manifest de xt0032rus/LineageOS.
  - Opcional: `kernel/platform/kernel-6.12/common` de `xt0032rus/kernel_platform_kernel-6.12_common`
    rama `myron-ksu-next` (GKI con KernelSU-Next).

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
