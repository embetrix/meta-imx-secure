# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

FILESEXTRAPATHS:prepend := "${THISDIR}/${PN}:"

# Enable client and supplicant debug traces in development, disable logs in production
EXTRA_OECMAKE:append = " \
    -DCFG_TEE_CLIENT_LOG_LEVEL=${@bb.utils.contains('IMX_SECURITY_PROFILE', 'dev', '3', '0', d)} \
    -DCFG_TEE_SUPP_LOG_LEVEL=${@bb.utils.contains('IMX_SECURITY_PROFILE', 'dev', '3', '0', d)} \
"

SRC_URI += "file://tee-supplicant-storage.conf"
SRC_URI:append = " ${@bb.utils.contains('IMX_SECURITY_PROFILE', 'dev', \
    'file://0001-libckteec-add-PKCS-11-v3.2-ML-DSA-and-ML-KEM-support.patch', '', d)}"

do_install:append() {
    install -d ${D}${systemd_system_unitdir}/tee-supplicant@.service.d
    sed -e 's|@base_bindir@|${base_bindir}|g' \
        -e 's|@sbindir@|${sbindir}|g' \
        -e 's|@localstatedir@|${localstatedir}|g' \
        ${UNPACKDIR}/tee-supplicant-storage.conf \
        > ${D}${systemd_system_unitdir}/tee-supplicant@.service.d/storage.conf
    chmod 0644 ${D}${systemd_system_unitdir}/tee-supplicant@.service.d/storage.conf
}

FILES:${PN} += "${systemd_system_unitdir}/tee-supplicant@.service.d"

# OpenSSL and pkcs11-tool load the unversioned symlink at runtime
FILES_SOLIBSDEV = "${libdir}/libteec.so ${libdir}/libteeacl.so ${libdir}/libseteec.so ${libdir}/libasteec.so"
FILES:${PN} += "${libdir}/libckteec.so"
INSANE_SKIP:${PN} += "dev-so"
