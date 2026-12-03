# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

require linux-security.inc

FILESEXTRAPATHS:prepend := "${THISDIR}/linux-imx:"

SRC_URI += " \
            file://patches/v6.18/0002-arm64-dts-imx95-add-system-manager-reset.patch \
            file://patches/v6.18/0003-hantroenc-guard-compat-ioctl-handler.patch \
            file://imx-sm-reset.cfg \
            "
