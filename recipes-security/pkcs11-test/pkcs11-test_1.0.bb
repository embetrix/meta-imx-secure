# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

SUMMARY = "PKCS#11 tests for OP-TEE and SMW"
LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

SRC_URI = "file://pkcs11-test"
SRC_URI:append = "${@bb.utils.contains('IMX_SECURITY_PROFILE', 'dev', ' file://pkcs11-test-pqc.c', '', d)}"
S = "${UNPACKDIR}"

# Only the development client provides the PKCS#11 3.2 header and module
PQC_HELPER = "${@bb.utils.contains('IMX_SECURITY_PROFILE', 'dev', '${libexecdir}/pkcs11-test-pqc', '', d)}"
PQC_DEPENDS = "${@bb.utils.contains('IMX_SECURITY_PROFILE', 'dev', 'optee-client', '', d)}"
DEPENDS = "${PQC_DEPENDS}"
RDEPENDS:${PN} = "bash opensc openssl-bin coreutils diffutils ${PQC_DEPENDS}"

do_compile() {
    if [ -n "${PQC_HELPER}" ]; then
        ${CC} ${CPPFLAGS} ${CFLAGS} ${S}/pkcs11-test-pqc.c -o pkcs11-test-pqc ${LDFLAGS} -ldl
    fi
}

do_install() {
    install -d ${D}${bindir}
    sed -e 's|@libdir@|${libdir}|g' -e 's|@pqc_helper@|${PQC_HELPER}|g' \
        ${S}/pkcs11-test > ${D}${bindir}/pkcs11-test
    chmod 0755 ${D}${bindir}/pkcs11-test
    if [ -n "${PQC_HELPER}" ]; then
        install -D -m 0755 pkcs11-test-pqc ${D}${PQC_HELPER}
    fi
}
