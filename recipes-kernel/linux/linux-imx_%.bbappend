# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

require linux-security.inc

FILESEXTRAPATHS:prepend := "${THISDIR}/linux-imx:"

SRC_URI += " \
            file://patches/v6.18/0002-arm64-dts-imx95-add-system-manager-reset.patch \
            file://patches/v6.18/0003-hantroenc-guard-compat-ioctl-handler.patch \
            file://imx-sm-reset.cfg \
            "

# NXP applied the SELinux overlayfs fix twice in LF6.18.54-2.2.0
SRC_URI += "${@oe.utils.conditional('SRCREV', '95410b04686fe850013838671606751bf66370a4', \
            'file://patches/v6.18/0004-selinux-revert-duplicate-overlayfs-backport.patch', '', d)}"

SRC_URI:append:imx95-15x15-lpddr4x-frdm = " \
    file://patches/v6.18/0005-imx95-frdm-raspberrypi-dsi-7inch.patch \
    file://patches/v6.18/0006-regulator-rpi-panel-v2-cache-reset-state.patch \
    file://patches/v6.18/0007-drm-panel-ili9881c-frdm-imx95-pixel-clock.patch \
    file://raspberrypi-dsi-7inch.cfg \
"
