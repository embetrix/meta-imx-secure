# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

# SPSDK 3.12 needs cryptography >= 48.0.1 and < 50 on the build host
PV:class-native = "49.0.0"
PYPI_SRC_URI:append:class-native = ";name=cryptography49"
SRC_URI[cryptography49.sha256sum] = "f89660a348f4f78a92366240a61404e337586ef7f5909a2fef59ca88ef505493"

# The old backports are already in this release
SRC_URI:class-native = "file://0001-pyproject.toml-remove-benchmark-disable-option.patch"

require python3-cryptography-49-crates.inc

# Use Yocto's Python headers instead of guessing from PYO3_CROSS_LIB_DIR
CFLAGS:append:class-native = " -I${STAGING_INCDIR}/${PYTHON_DIR}"
