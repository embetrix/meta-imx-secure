# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

inherit signing

# Prefunction shell exports do not reach the signing task
export OPENSSL_CONF = "${STAGING_LIBDIR_NATIVE}/openssl-provider-signing.cnf"
export OPENSSL_MODULES = "${STAGING_LIBDIR_NATIVE}/ossl-modules"
export PKCS11_PROVIDER_MODULE = "${SIGNING_PKCS11_MODULE_${IMX_PKCS11_ROLE}_}"

IMX_PKCS11_KEY = "${WORKDIR}/${IMX_PKCS11_ROLE}.key"
IMX_PKCS11_PREPARE = "imx_pkcs11_prepare"

python () {
    role = d.getVar("IMX_PKCS11_ROLE")
    # signing.bbclass checks host module paths before the native sysroot exists
    uri = d.getVarFlag("IMX_SOFTHSM_URI", role)
    if uri and not d.getVarFlag("SIGNING_PKCS11_URI", role):
        name = "_SIGNING_PKCS11_URI_%s_" % role
        d.setVar(name, uri)
        d.setVarFlag(name, "export", "1")
        d.setVar("PKCS11_PROVIDER_MODULE", "${STAGING_LIBDIR_NATIVE}/softhsm/libsofthsm2.so")

    if role == "fit":
        # Keep token references out of the local PEM directory
        d.setVar("UBOOT_SIGN_KEYDIR", "${B}/fit-signing")
        d.setVar("FIT_KERNEL_SIGN_KEYDIR", "${UBOOT_SIGN_KEYDIR}")
        d.setVar("FIT_KERNEL_SIGN_KEYNAME", "${UBOOT_SIGN_KEYNAME}")
        d.setVar("IMX_PKCS11_KEY", "${UBOOT_SIGN_KEYDIR}/${UBOOT_SIGN_KEYNAME}.key")
    elif role == "ima":
        d.setVar("IMA_EVM_PRIVKEY", "${IMX_PKCS11_KEY}")
        if not d.getVar("IMA_EVM_PRIVKEY_KEYID_OPT"):
            d.setVar("IMA_EVM_PRIVKEY_KEYID_OPT", "--keyid-from-cert ${IMA_EVM_X509}")
        d.appendVarFlag("do_image", "prefuncs", " imx_pkcs11_prepare")
        d.appendVarFlag("do_image", "file-checksums", " ${IMA_EVM_X509}:True")
    elif role == "modsign":
        if bb.data.inherits_class("module", d):
            # External modules use the kernel's shared key in their own sysroot
            d.appendVarFlag("do_install", "prefuncs", " signing_prepare")
        else:
            d.setVar("MODSIGN_PRIVKEY", "${IMX_PKCS11_KEY}")
    else:
        bb.fatal("Unsupported PKCS#11 signing recipe: %s" % d.getVar("PN"))
}

# signing.bbclass scans this directory even when all keys come from URIs
signing_prepare:prepend() {
    install -d "${STAGING_DIR_NATIVE}/var/lib/meta-signing.env.d"
}

imx_pkcs11_prepare() {
    signing_prepare
    if [ "${IMX_PKCS11_ROLE}" = "fit" ]; then
        install -d -m 0700 "${UBOOT_SIGN_KEYDIR}"
        install -m 0644 "${IMX_FIT_SIGN_CERT}" "${UBOOT_SIGN_KEYDIR}/${UBOOT_SIGN_KEYNAME}.crt"
    fi
    signing_create_uri_pem "${IMX_PKCS11_ROLE}" "${IMX_PKCS11_KEY}"
}
