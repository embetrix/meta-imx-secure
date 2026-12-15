# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

do_addto_recipe_sysroot[depends] += "opensc-native:do_populate_sysroot pkcs11-provider-native:do_populate_sysroot"
