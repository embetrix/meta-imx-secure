# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

# Enable ML-DSA and ML-KEM in the PKCS#11 TA
# https://github.com/TexasInstruments/Beyond-SDK/tree/main/collaterals/appnotes/sdaa594-OP-TEE_softPQC_Application_Note
FILESEXTRAPATHS:prepend := "${THISDIR}/optee-os:"

SRC_URI += " \
    file://0001-ta-pkcs11-return-an-error-instead-of-asserting-on-to.patch \
    file://0002-ta-pkcs11-import-mldsa-native-and-mlkem-native.patch \
    file://0003-ta-pkcs11-add-ML-DSA-and-ML-KEM-identifiers-to-the-T.patch \
    file://0004-ta-pkcs11-implement-ML-DSA-and-ML-KEM-processing.patch \
    file://0005-ta-pkcs11-add-ML-DSA-and-ML-KEM-support.patch \
"

LICENSE:append = " & (Apache-2.0 | ISC | MIT)"
LIC_FILES_CHKSUM += " \
    file://ta/pkcs11/mldsa-native/LICENSE;md5=57d860d354e65e10bbeba94c134183ec \
    file://ta/pkcs11/mlkem-native/LICENSE;md5=dbb448df1f0e5005fc53ae44fbac578e \
"

EXTRA_OEMAKE:append = " CFG_PKCS11_TA_ML_DSA=y CFG_PKCS11_TA_ML_KEM=y"
