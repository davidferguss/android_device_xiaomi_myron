#
# SPDX-FileCopyrightText: The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#
# Apply the source patches needed by device/xiaomi/myron.
# Runs on ". build/envsetup.sh"; patches already present are skipped.
#

myron_apply_patches() (
    top="$(gettop 2>/dev/null || pwd)"

    for dir in "${top}"/device/xiaomi/myron/patches/*/; do
        [ -d "${dir}" ] || continue
        # kernel_platform_kernel-6.12_common -> kernel/platform/kernel-6.12/common
        project="$(basename "${dir}" | sed 's|_|/|g')"
        [ -e "${top}/${project}/.git" ] || {
            echo "myron: ${project} not found, skipping its patches" >&2
            continue
        }
        for patch in "${dir}"*.patch; do
            subject="$(sed -n 's/^Subject: \(\[PATCH[^]]*\] \)\?//p' "${patch}" | head -1)"
            if git -C "${top}/${project}" log -200 --format=%s | grep -qF "${subject}"; then
                continue
            fi
            if git -C "${top}/${project}" am -q "${patch}"; then
                echo "myron: applied $(basename "${patch}") to ${project}"
            else
                git -C "${top}/${project}" am --abort
                echo "myron: FAILED to apply $(basename "${patch}") to ${project}" >&2
            fi
        done
    done
)

myron_apply_patches
