# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

FILESEXTRAPATHS:prepend := "${THISDIR}/linux:"

# Sign kernel modules
inherit kernel-modsign
do_configure[prefuncs] += "${IMX_PKCS11_PREPARE}"
do_configure[file-checksums] += "${MODSIGN_X509}:True ${IMA_EVM_X509}:True"

# Trust the IMA/EVM and AVB certificates
KERNEL_TRUSTED_KEYS = "${AVB_X509} ${IMA_EVM_X509}"
inherit kernel-trusted-keys

SRC_URI += " \
            file://patches/v6.18/0001-dm-verity-add-CONFIG_DM_VERITY_REQUIRE_ROOTHASH_SIG.patch \
            file://dev-mapper.cfg \
            file://ext4.cfg \
            file://erofs.cfg \
            file://squashfs.cfg \
            file://hwrng.cfg \
            file://netfilter.cfg \
            file://ipsec.cfg \
            file://crypto.cfg \
            file://rpmb.cfg \
            file://kmod-sign.cfg \
            ${@bb.utils.contains('MACHINE_FEATURES', 'optee-ftpm', 'file://optee-ftpm.cfg', '', d)} \
            ${@bb.utils.contains('DISTRO_FEATURES', 'ima', 'file://ima-evm.cfg', '', d)} \
            ${@bb.utils.contains('DISTRO_FEATURES', 'selinux', 'file://selinux.cfg', '', d)} \
            ${@bb.utils.contains('IMX_SECURITY_PROFILE', 'prod', 'file://security-harden.cfg', '', d)} \
            "
