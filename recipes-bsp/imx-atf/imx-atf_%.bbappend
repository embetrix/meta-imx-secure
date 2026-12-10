# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

# Keep boot logs but disable debug features in production builds
PACKAGECONFIG:remove = "${@bb.utils.contains('IMX_SECURITY_PROFILE', 'prod', 'debug', '', d)}"
EXTRA_OEMAKE:append = " ${@bb.utils.contains('IMX_SECURITY_PROFILE', 'prod', \
    'CRASH_REPORTING=0 ENABLE_BACKTRACE=0 ENABLE_CONSOLE_GETC=0', '', d)}"
