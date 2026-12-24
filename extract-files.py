#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# SPDX-FileCopyrightText: 2026 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

import struct

import extract_utils.tools
from extract_utils.fixups_blob import (
    BlobFixupCtx,
    File,
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)

namespace_imports = [
    'device/xiaomi/sm8850-common',
    'hardware/qcom-caf/sm8850',
    'hardware/xiaomi',
    'vendor/qcom/opensource/commonsys-intf/display',
    'vendor/xiaomi/sm8850-common',
]

lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
}

def blob_fixup_chi_torch_shdr_guard(
    ctx: BlobFixupCtx,
    file: File,
    file_path: str,
    *args,
    **kwargs,
):
    """Guard ExtensionModule::IsSHDRPreviewCaptureUsecase against invalid camera IDs.

    CamX::HAL3Module::SubmitRequestForTorch calls OverrideProcessRequest with
    logicalCameraId = -1 (0xFFFFFFFF). Without a bounds check,
    IsSHDRPreviewCaptureUsecase reads past ExtensionModule and crashes the
    camera provider with SIGSEGV.
    """
    sig = bytes.fromhex(
        '3f2303d5'  # paciasp
        'ff8301d1'  # sub sp, sp, #0x60
        'fd7b01a9'  # stp x29, x30, [sp, #0x10]
        'f91300f9'  # str x25, [sp, #0x20]
        'f85f03a9'  # stp x24, x23, [sp, #0x30]
        'f65704a9'  # stp x22, x21, [sp, #0x40]
        'f44f05a9'  # stp x20, x19, [sp, #0x50]
        'fd430091'  # add x29, sp, #0x10
        'f403012a'  # mov w20, w1
        'f50300aa'  # mov x21, x0
    )

    with open(file_path, 'rb') as f:
        data = bytearray(f.read())

    if data.count(sig) != 1:
        raise ValueError(
            f'{file_path}: expected 1 IsSHDRPreviewCaptureUsecase signature, '
            f'found {data.count(sig)}'
        )

    func_off = data.index(sig)
    patch_off = func_off + 4
    resume_off = func_off + 8

    e_phoff = struct.unpack_from('<Q', data, 32)[0]
    e_phentsize = struct.unpack_from('<H', data, 54)[0]
    e_phnum = struct.unpack_from('<H', data, 56)[0]

    rx_ph = None
    for i in range(e_phnum):
        ph = e_phoff + i * e_phentsize
        p_type, p_flags, p_offset, _p_vaddr, _p_paddr, p_filesz, p_memsz, p_align = (
            struct.unpack_from('<IIQQQQQQ', data, ph)
        )
        if p_type == 1 and p_flags == 5:
            rx_ph = (ph, p_offset, p_filesz, p_memsz, p_align)
            break

    if rx_ph is None:
        raise ValueError(f'{file_path}: RX PT_LOAD segment not found')

    ph, p_offset, p_filesz, p_memsz, p_align = rx_ph
    cave_off = (p_offset + p_filesz + 15) & ~15
    page_end = (p_offset + p_filesz + p_align - 1) & ~(p_align - 1)
    stub_size = 28

    if cave_off + stub_size > page_end or any(data[cave_off : cave_off + stub_size]):
        raise ValueError(f'{file_path}: insufficient zero padding in RX segment')

    def enc_b(pc: int, target: int) -> int:
        off = target - pc
        assert off % 4 == 0 and -(1 << 27) <= off < (1 << 27)
        return 0x14000000 | ((off >> 2) & 0x03FFFFFF)

    stub = struct.pack(
        '<7I',
        0x71003C3F,                        # cmp  w1, #0xf
        0x54000068,                        # b.hi +0x0c (return 0)
        0xD10183FF,                        # sub  sp, sp, #0x60
        enc_b(cave_off + 12, resume_off),  # b    func_off + 8
        0x2A1F03E0,                        # mov  w0, wzr
        0xD50323BF,                        # autiasp
        0xD65F03C0,                        # ret
    )

    data[cave_off : cave_off + stub_size] = stub
    struct.pack_into('<I', data, patch_off, enc_b(patch_off, cave_off))

    new_sz = (cave_off + stub_size) - p_offset
    if new_sz > p_filesz:
        struct.pack_into('<Q', data, ph + 32, new_sz)
        struct.pack_into('<Q', data, ph + 40, max(p_memsz, new_sz))

    with open(file_path, 'wb') as f:
        f.write(data)


# Binary patches. These blobs are pinned in proprietary-files.txt with the
# stock and the patched SHA-1, so extracting from another global or Chinese
# build keeps the tested binaries instead of replacing them:
#   odm/lib64/libvega_common.so            global OS4.0.4.0.XPMMIXM
#   odm/lib64/libvega_common_ecd.so        global OS4.0.4.0.XPMMIXM
#   odm/lib64/libmialgoengine_custom.so    myron OS4.0.6.0.XPMCNXM
#   odm/lib64/libmicamera_adapter.so       global OS4.0.4.0.XPMMIXM
#   odm/lib64/hw/com.qti.chi.override.so   global OS4.0.4.0.XPMMIXM
# When one of them changes, update both hashes in proprietary-files.txt.
blob_fixups: blob_fixups_user_type = {
    # Keep optional object-tracker tuning out of the shell-owned directory.
    # Pinned: global OS4.0.4.0.XPMMIXM.
    (
        'odm/lib64/libvega_common.so',
        'odm/lib64/libvega_common_ecd.so',
    ): blob_fixup()
        .binary_regex_replace(
            rb'/data/local/tmp/objecttrack_params\.json',
            b'/data/vendor/camera/objecttrack.json'.ljust(39, b'\0'),
        ),
    'vendor/etc/sensors/hals.conf': blob_fixup()
        .regex_replace(r'sensors\.qsh\.so', 'sensors.qsh_wrapper.so')
        .regex_replace(r'(?m)^sensors\.xiaomi\.v2\.so\n?', '')
        .regex_replace(r'(?m)^sensors\.qsh_wrapper\.so$',
                       'sensors.qsh_wrapper.so\nsensors.xiaomi.v2.so'),
    'odm/bin/hw/vendor.xiaomi.sensor.citsensorservice.aidl': blob_fixup()
        .replace_needed('libtinyxml2.so', 'libtinyxml2-v36.so')
        .replace_needed('android.hardware.graphics.common-V6-ndk.so',
                        'android.hardware.graphics.common-V7-ndk.so'),
    (
        'odm/etc/camera/snsc_bokeh_motiontuning.xml',
        'odm/etc/camera/snsc_enhance_motiontuning.xml',
        'odm/etc/camera/snsc_noface_motiontuning.xml',
        'odm/etc/camera/snsc_motiontuning.xml'
    ): blob_fixup()
        .regex_replace('xml=version', 'xml version'),
    (
        'vendor/lib64/libcameraopt.so',
    ): blob_fixup()
        .add_needed('libprocessgroup_shim.so'),
    (
        'odm/lib64/libAncHumanPreviewBokeh.so',
        'odm/lib64/libarcsoft_beautyshot.so',
        'odm/lib64/libMiEmojiEffect.so',
        'odm/lib64/libMiPhotoFilter.so',
        'odm/lib64/libpendant_wrapper.so',
        'odm/lib64/libMiVideoFilter.so',
        'odm/lib64/libwa_widelens_undistort.so',
    ): blob_fixup()
        .clear_symbol_version('AHardwareBuffer_allocate')
        .clear_symbol_version('AHardwareBuffer_describe')
        .clear_symbol_version('AHardwareBuffer_lockPlanes')
        .clear_symbol_version('AHardwareBuffer_release')
        .clear_symbol_version('AHardwareBuffer_unlock')
        .clear_symbol_version('AHardwareBuffer_lock')
        .clear_symbol_version('AHardwareBuffer_isSupported'),
    (
       'odm/lib64/camera/components/com.qti.node.dewarp.so',
       'odm/lib64/vendor.qti.hardware.camera.offlinecamera-service-impl.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.graphics.allocator-V1-ndk.so',
            'android.hardware.graphics.allocator-V2-ndk.so'
        ),
    (
       'vendor/lib64/vendor.xiaomi.hardware.camera.injection-V1-ndk.so',
       'vendor/lib64/vendor.xiaomi.hardware.camera.injection-client.so',
       'vendor/lib64/vendor.xiaomi.hardware.camera.injection-service.so',
    ): blob_fixup()
        .replace_needed(
            'android.hardware.camera.device-V1-ndk.so',
            'android.hardware.camera.device-V2-ndk.so'
        ),
    (
        'odm/lib64/camera/plugins/com.xiaomi.plugin.losslessjpeg.so'
    ): blob_fixup()
        .replace_needed(
            'libdng_sdk.so',
            'libdng_sdk-myron.so'
        ),
    (
        "odm/bin/hw/vendor.qti.camera.provider-service_64",
        "odm/lib64/camera/components/com.mi.node.fd.so",
        "odm/lib64/camera/components/com.qti.node.fd.so",
        "odm/lib64/camera/dynamicplugins/com.xiaomi.plugin.mialgoallinone.so",
        "odm/lib64/camera/plugins/com.xiaomi.plugin.anchor.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.asd.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcamb2y.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcamformatconvertor.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcamheic.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcamjpeg.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcammfnr.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcammlawb.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcamyuveis.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcamyuvreprocess.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offcamyuvsplit.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineawbideal.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineb2y.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineehdr.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineformatconvertor.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlinehdrraw2y.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineheic.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlinei2y.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlinejpeg.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlinemfnr.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlinemlawb.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlinetintless.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlinetintlesshdr.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineyuveis.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineyuvreprocess.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineyuvsplit.so",
        "odm/lib64/camera/preloadplugins/com.xiaomi.plugin.offlineyuvwarp.so",
        "odm/lib64/com.xiaomi.plugin.ecdengine.so",
        "odm/lib64/com.xiaomi.stubv1.camx.so",
        "odm/lib64/hw/camera.qcom.core.so",
        "odm/lib64/libcamxdumpinforecorder.so",
        "odm/lib64/libmicamera_hal_core.so",
        "odm/lib64/libmicamera_aidl_provider.so",
        "odm/lib64/libsimulation.so",
    ): blob_fixup()
        .replace_needed(
            'libtinyxml2.so',
            'libtinyxml2-v36.so'
        ),
    # Leica camera (lolipuru/device_xiaomi_myron-miuicamera-leica).
    # Pinned: libmialgoengine_custom.so from myron OS4.0.6.0.XPMCNXM,
    # libmicamera_adapter.so from global OS4.0.4.0.XPMMIXM.
    'odm/lib64/libmialgoengine_custom.so': blob_fixup()
        .sig_replace('20 01 48 7A 21 02 02 54 00 E4 00 6F', '20 01 48 7A 1F 20 03 D5 00 E4 00 6F'),
    'odm/lib64/libmicamera_adapter.so': blob_fixup()
        .binary_regex_replace(
            (
                b'\\?\x23\x03\xd5\xff\xc3\x01\xd1\xfd\\{\x04\xa9'
                b'(\xf5\\+\x00\xf9\xf4\x4f\x06\xa9\xfd\x03\x01\x91'
                b'\x55\xd0\x3b\xd5\x00\xe4\x00\x6f\xa8\x16\x40\xf9'
                b'\xa8\x83\x1f\xf8\xe8\x43\x00\x91\x20\x00\x40\xf9'
                b'\x81\xfc\xff\x90\x21\x88\x09\x91)'
            ),
            b'\x5f\x24\x03\xd5\x00\x00\x80\x52\xc0\x03\x5f\xd6\\1',
        )
        .binary_regex_replace(
            (
                b'\\?\x23\x03\xd5\xff\xc3\x01\xd1\xfd\\{\x04\xa9'
                b'(\xf5\\+\x00\xf9\xf4\x4f\x06\xa9\xfd\x03\x01\x91'
                b'\x55\xd0\x3b\xd5\x00\xe4\x00\x6f\xa8\x16\x40\xf9'
                b'\xa8\x83\x1f\xf8\xe8\x43\x00\x91\x20\x00\x40\xf9'
                b'\xc1\xfb\xff\x90\x21\x88\x09\x91)'
            ),
            b'\x5f\x24\x03\xd5\x00\x00\x80\x52\xc0\x03\x5f\xd6\\1',
        ),
    # Pinned: global OS4.0.4.0.XPMMIXM.
    'odm/lib64/hw/com.qti.chi.override.so': blob_fixup()
        .call(blob_fixup_chi_torch_shdr_guard, need_tmp_dir=False),
}  # fmt: skip

module = ExtractUtilsModule(
    'myron',
    'xiaomi',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
    add_firmware_proprietary_file=True,
)

if __name__ == '__main__':
    utils = ExtractUtils.device_with_common(
        module, 'sm8850-common', module.vendor
    )
    utils.run()
