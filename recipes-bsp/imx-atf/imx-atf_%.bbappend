# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

# Show handoff and crash details in production test builds
PACKAGECONFIG:remove = "${@bb.utils.contains('IMX_SECURITY_PROFILE', 'prod', 'debug', '', d)}"
EXTRA_OEMAKE:append = " ${@bb.utils.contains('IMX_SECURITY_PROFILE', 'prod', \
    'LOG_LEVEL=40 CRASH_REPORTING=1 ENABLE_BACKTRACE=1 ENABLE_CONSOLE_GETC=0', '', d)}"
