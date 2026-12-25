# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

SUMMARY = "NXP SPSDK image signing tools"
HOMEPAGE = "https://github.com/nxp-mcuxpresso/spsdk"
LICENSE = "BSD-3-Clause & MIT & PD"
LIC_FILES_CHKSUM = " \
    file://LICENSE;md5=863e3c0c79e2589ac9d16c3918e115d1 \
    file://${UNPACKDIR}/deps/argparse_addons-0.12.0/LICENSE;md5=515e9da3e929c7b40dd13458363110a7 \
    file://${UNPACKDIR}/deps/bincopy-20.1.1/LICENSE;md5=d9aa4ec07de78abae21c490c9ffe61bd \
    file://${UNPACKDIR}/deps/click-command-tree-1.2.0/LICENSE;md5=122e43f068614f96d22b996070de2fd3 \
    file://${UNPACKDIR}/deps/click_option_group-0.5.9/LICENSE;md5=0b41de2509ab6cfdc7b957c8e82956d0 \
    file://${UNPACKDIR}/deps/crcmod_plus-2.3.6/LICENSE.txt;md5=f9a19291627cad2d1dfbfcf3c9fb85c2 \
    file://${UNPACKDIR}/deps/deepmerge-2.0/LICENSE;md5=5461efe2d19ce359c7d72d7be3c05e1c \
    file://${UNPACKDIR}/deps/hexdump-3.3/PKG-INFO;beginline=8;endline=8;md5=b46c242890afc1ecfe0faa5b6dcf2a69 \
    file://${UNPACKDIR}/deps/libusbsio-2.2.1/LICENSE.txt;md5=5b6b7f04e1394b554d36c93c4abdb23b \
    file://${UNPACKDIR}/deps/libusbsio-2.2.1/LICENSE-hidapi-bsd.txt;md5=146f1fc708cdb0edb71523b71655411a \
    file://${UNPACKDIR}/deps/python_pkcs11-0.10.1/LICENSE;md5=f68bda54505b4002e6ec86e08125ef79 \
    file://${UNPACKDIR}/deps/sly-0.5/LICENSE;md5=40c72247cf23e6d5397482dae055914a \
    file://${UNPACKDIR}/deps/spsdk_pkcs11-0.3.8/LICENSE;md5=fe2a425fb1f291c670f58b9e3771878e \
    file://${UNPACKDIR}/deps/t61codec-1.0.1/LICENSE;md5=cc5ee59e5774aa449f71b7d02433ddf3 \
    file://${UNPACKDIR}/deps/x690-1.0.0.post1/LICENSE.txt;md5=32e321618dd99d9983a92a83fa679f55 \
"

inherit pypi python_setuptools_build_meta dos2unix native

# libusbsio ships prebuilt libraries for these Linux hosts
COMPATIBLE_HOST = "(aarch64|x86_64).*-linux$"

# Build the packages missing or too old in Wrynose alongside SPSDK
PYPI_SOURCE = "https://files.pythonhosted.org/packages/source"
SRC_URI += " \
    ${PYPI_SOURCE}/a/argparse_addons/argparse_addons-0.12.0.tar.gz;name=argparse_addons;subdir=deps \
    ${PYPI_SOURCE}/b/bincopy/bincopy-20.1.1.tar.gz;name=bincopy;subdir=deps \
    ${PYPI_SOURCE}/c/click_command_tree/click_command_tree-1.2.0.tar.gz;name=click_command_tree;subdir=deps \
    ${PYPI_SOURCE}/c/click_option_group/click_option_group-0.5.9.tar.gz;name=click_option_group;subdir=deps \
    ${PYPI_SOURCE}/c/crcmod_plus/crcmod_plus-2.3.6.tar.gz;name=crcmod_plus;subdir=deps \
    ${PYPI_SOURCE}/d/deepmerge/deepmerge-2.0.tar.gz;name=deepmerge;subdir=deps \
    ${PYPI_SOURCE}/h/hexdump/hexdump-3.3.zip;name=hexdump;subdir=deps/hexdump-3.3 \
    ${PYPI_SOURCE}/l/libusbsio/libusbsio-2.2.1.tar.gz;name=libusbsio;subdir=deps \
    ${PYPI_SOURCE}/p/python_pkcs11/python_pkcs11-0.10.1.tar.gz;name=python_pkcs11;subdir=deps \
    ${PYPI_SOURCE}/s/sly/sly-0.5.tar.gz;name=sly;subdir=deps \
    ${PYPI_SOURCE}/s/spsdk_pkcs11/spsdk_pkcs11-0.3.8.tar.gz;name=spsdk_pkcs11;subdir=deps \
    ${PYPI_SOURCE}/t/t61codec/t61codec-1.0.1.tar.gz;name=t61codec;subdir=deps \
    ${PYPI_SOURCE}/x/x690/x690-1.0.0.post1.tar.gz;name=x690;subdir=deps \
    file://0001-use-yocto-dependencies.patch \
    file://0001-allow-flit-core-3.patch;patchdir=${UNPACKDIR}/deps/t61codec-1.0.1 \
    file://spsdk_pkcs11_signer.py \
"

SRC_URI[sha256sum] = "cca81c81fc6a8614ac38ef974b17da2d41ae2f51e8ab8cf952ab7849dfd6174c"
SRC_URI[argparse_addons.sha256sum] = "6322a0dcd706887e76308d23136d5b86da0eab75a282dc6496701d1210b460af"
SRC_URI[bincopy.sha256sum] = "e94a498b9a4abe76703c3772aad466f1563b4fc9809da7965f11bc77094093b9"
SRC_URI[click_command_tree.sha256sum] = "3e7f5db9f3eccc2eccab40f7979355efe6d5123c958b748dee9c242a38364d6c"
SRC_URI[click_option_group.sha256sum] = "f94ed2bc4cf69052e0f29592bd1e771a1789bd7bfc482dd0bc482134aff95823"
SRC_URI[crcmod_plus.sha256sum] = "d18de4d8f00a1db9747a104daa13b1164ef82e5bd684dedd9d03ecbca52c5af0"
SRC_URI[deepmerge.sha256sum] = "5c3d86081fbebd04dd5de03626a0607b809a98fb6ccba5770b62466fe940ff20"
SRC_URI[hexdump.sha256sum] = "d781a43b0c16ace3f9366aade73e8ad3a7bd5137d58f0b45ab2d3f54876f20db"
SRC_URI[libusbsio.sha256sum] = "65c7180d7f7717670d8c3c320f1a3f45d5c73bb13c6576790fc1a7818e380254"
SRC_URI[python_pkcs11.sha256sum] = "e0d7ccede3b3145a678d7c8c59b3c64dcebeb77c9146ad3394a4b1309c4ab2a2"
SRC_URI[sly.sha256sum] = "251d42015e8507158aec2164f06035df4a82b0314ce6450f457d7125e7649024"
SRC_URI[spsdk_pkcs11.sha256sum] = "fc7b61eed173a549fe84bb8c40b18660bc884ebccd46fe8ac83604ac6d0f9d6c"
SRC_URI[t61codec.sha256sum] = "4d854f40017ef39e699291a57a9891c74630facb370b94238284eb9a475ae23f"
SRC_URI[x690.sha256sum] = "3a2a8a4e479079188aa6e847814981286b8f1c19569898fa3fe573ee0ce05349"

DEPENDS += " \
    python3-cython-native \
    python3-flit-core-native \
    python3-hatch-vcs-native \
    python3-hatchling-native \
    python3-setuptools-scm-native \
"

# SPSDK uses cryptography 48.0.1 or later for ML-DSA
RDEPENDS:${PN} += " \
    python3-asn1crypto-native \
    python3-bitstring-native \
    python3-cached-property-native \
    python3-chardet-native \
    python3-click-native \
    python3-colorama-native \
    python3-cryptography-native (>= 48.0.1) \
    python3-fastjsonschema-native \
    python3-filelock-native \
    python3-humanfriendly-native \
    python3-importlib-metadata-native \
    python3-packaging-native \
    python3-platformdirs-native \
    python3-prettytable-native \
    python3-pyasn1-native \
    python3-pyelftools-native \
    python3-pyserial-native \
    python3-pyyaml-native \
    python3-requests-native \
    python3-ruamel-yaml-native \
    python3-setuptools-native (>= 82.0.1) \
    python3-setuptools-scm-native \
    python3-typing-extensions-native \
"

do_convert_crlf_to_lf() {
    dos2unix ${S}/requirements.txt ${S}/pyproject.toml ${S}/spsdk/apps/utils/common_cli_options.py
}

do_compile:append() {
    for src in ${UNPACKDIR}/deps/*; do
        pyproject-build --no-isolation --wheel --outdir ${PEP517_WHEEL_PATH}/deps "$src"
    done
}

do_install:append() {
    for wheel in ${PEP517_WHEEL_PATH}/deps/*.whl; do
        nativepython3 -m installer ${INSTALL_WHEEL_COMPILE_BYTECODE} \
            --interpreter "${USRBINPATH}/env ${PEP517_INSTALL_PYTHON}" \
            --prefix=${prefix} --destdir=${D} "$wheel"
    done
    find ${D} -path '*.dist-info/RECORD' -delete
    install -m 0644 ${UNPACKDIR}/spsdk_pkcs11_signer.py ${D}${PYTHON_SITEPACKAGES_DIR}/

    # Drop hexdump sample data and USB libraries for other hosts
    rm -rf ${D}${prefix}/data
    find ${D}${PYTHON_SITEPACKAGES_DIR}/libusbsio/bin -mindepth 1 -maxdepth 1 \
        ! -name linux_${BUILD_ARCH} -exec rm -rf {} +
}
