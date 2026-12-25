# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

SRC_URI:append = " ${@bb.utils.contains('IMX_SECURITY_PROFILE', 'dev', \
    'file://0001-xtest-pkcs11_1000-export-the-token-setup-helpers.patch \
     file://0002-xtest-pkcs11-add-ML-DSA-and-ML-KEM-regression-cases.patch', '', d)}"
