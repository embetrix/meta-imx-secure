# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

inherit signing

# Prefunction shell exports do not reach the signing task
export OPENSSL_CONF = "${STAGING_LIBDIR_NATIVE}/openssl-provider-signing.cnf"
export OPENSSL_MODULES = "${STAGING_LIBDIR_NATIVE}/ossl-modules"
export PKCS11_PROVIDER_MODULE = "${SIGNING_PKCS11_MODULE_${IMX_PKCS11_ROLE}_}"

IMX_PKCS11_ROLE = "fit"
IMX_FIT_SIGN_PREPARE = "imx_fit_sign_prepare"

# Keep token references out of machine and recipe-specific PEM directories
UBOOT_SIGN_KEYDIR:forcevariable = "${B}/fit-signing"
FIT_KERNEL_SIGN_KEYDIR:forcevariable = "${UBOOT_SIGN_KEYDIR}"
FIT_KERNEL_SIGN_KEYNAME:forcevariable = "${UBOOT_SIGN_KEYNAME}"

imx_fit_sign_prepare() {
    signing_prepare
    signing_use_role "${IMX_PKCS11_ROLE}"
    install -d -m 0700 "${UBOOT_SIGN_KEYDIR}"
    signing_create_uri_pem "${IMX_PKCS11_ROLE}" "${UBOOT_SIGN_KEYDIR}/${UBOOT_SIGN_KEYNAME}.key"
    install -m 0644 "${IMX_FIT_SIGN_CERT}" "${UBOOT_SIGN_KEYDIR}/${UBOOT_SIGN_KEYNAME}.crt"
}
