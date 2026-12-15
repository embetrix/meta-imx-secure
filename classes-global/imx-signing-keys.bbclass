# SPDX-License-Identifier: MIT
# Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

# Shared signing key checks
# Generate keys and a kas fragment with tools/generate-signing-keys.sh

def imx_validate_signing_flags(d):
    for name in ("IMX_SIGN_ENABLE", "IMX_SIGN_PQC_ENABLE", "IMX_SIGN_DEBUG", "UBOOT_SIGN_ENABLE",
                 "IMX_FIT_AHAB_ENABLE"):
        value = d.getVar(name)
        if value is not None and value not in ("0", "1"):
            bb.fatal("%s must be 0 or 1" % name)

def imx_pkcs11_roles(d):
    import re

    roles = set()
    for name in ("SIGNING_PKCS11_URI", "IMX_SOFTHSM_URI"):
        for role in [None, *(d.getVarFlags(name) or {})]:
            uri = d.getVarFlag(name, role) if role else d.getVar(name)
            if re.search(r"(?:^|[:;?&])pin-value=", uri or "", re.I):
                bb.fatal("%s must use pin-source instead of pin-value" % name)
            if role and uri:
                roles.add(role)
    return " ".join(sorted(roles))

def imx_fit_key_checksums(d, prefix="UBOOT_SIGN"):
    import os

    if d.getVar(prefix + "_ENABLE") != "1":
        return ""
    if bb.utils.contains("IMX_PKCS11_ROLES", "fit", True, False, d):
        return (d.getVar("IMX_FIT_SIGN_CERT") or "") + ":True"
    return " ".join(os.path.join(d.getVar(prefix + "_KEYDIR"),
                                 d.getVar(prefix + "_KEYNAME") + suffix) + ":True"
                    for suffix in (".key", ".crt"))

def imx_validate_fit_signing_keys(d, prefix="UBOOT_SIGN"):
    import os
    import re

    enabled = d.getVar(prefix + "_ENABLE")
    if enabled in (None, "0"):
        return
    if enabled != "1":
        bb.fatal("%s_ENABLE must be 0 or 1" % prefix)
    keyname = d.getVar(prefix + "_KEYNAME") or ""
    if not re.fullmatch(r"[A-Za-z0-9_-][A-Za-z0-9_.-]*", keyname):
        bb.fatal("%s_KEYNAME must be a filename without a path" % prefix)
    if bb.utils.contains("IMX_PKCS11_ROLES", "fit", True, False, d):
        if d.getVar("FIT_SIGN_ALG") not in ("rsa2048", "rsa3072", "rsa4096"):
            bb.fatal("PKCS#11 FIT signing supports rsa2048, rsa3072 or rsa4096")
        if d.getVar("FIT_GENERATE_KEYS") == "1" or d.getVar("FIT_SIGN_INDIVIDUAL") == "1":
            bb.fatal("PKCS#11 FIT signing requires FIT_GENERATE_KEYS = 0 and FIT_SIGN_INDIVIDUAL = 0")
        path = d.getVar("IMX_FIT_SIGN_CERT") or ""
        if not os.path.isabs(path) or any(c.isspace() for c in path) or ":" in path:
            bb.fatal("IMX_FIT_SIGN_CERT must be an absolute path without spaces or colons")
        if not os.path.isfile(path) or not os.access(path, os.R_OK) or not os.path.getsize(path):
            bb.fatal("Missing, empty or unreadable FIT certificate: %s" % path)
        return
    keydir = d.getVar(prefix + "_KEYDIR") or ""
    if not os.path.isabs(keydir) or any(c.isspace() for c in keydir) or ":" in keydir:
        bb.fatal("%s_KEYDIR must be an absolute path without spaces or colons" % prefix)
    for suffix in (".key", ".crt"):
        path = os.path.join(keydir, keyname + suffix)
        if not os.path.isfile(path) or not os.access(path, os.R_OK) or not os.path.getsize(path):
            bb.fatal("Missing, empty or unreadable FIT signing key or certificate: %s\n"
                     "Run tools/generate-signing-keys.sh --key-dir <KEY_DIR> to generate FIT keys" % path)

def imx_validate_signing_keys(d):
    import os

    imx_validate_signing_flags(d)
    if d.getVar("IMX_SIGN_ENABLE") != "1":
        return

    errors = []
    keydir = d.getVar("IMX_SIGN_KEYDIR") or ""
    keydirs = [("IMX_SIGN", keydir)]
    if d.getVar("IMX_SIGN_PQC_ENABLE") == "1":
        keydirs.append(("IMX_SIGN_PQC", d.getVar("IMX_SIGN_PQC_KEYDIR") or ""))
    config = d.getVar("IMX_SIGN_CONFIG") or ""
    paths = [(prefix + "_KEYDIR", path) for prefix, path in keydirs]
    if config:
        paths.append(("IMX_SIGN_CONFIG", config))
    for name, path in paths:
        if not os.path.isabs(path) or any(c.isspace() for c in path) or ":" in path:
            errors.append("%s must be an absolute path without spaces or colons" % name)
    for prefix, path in keydirs:
        if not os.path.isdir(path):
            errors.append("%s_KEYDIR does not exist: %s" % (prefix, path))

    if config:
        # SPSDK checks the keys referenced by a custom YAML file during signing
        files = [("IMX_SIGN_CONFIG", config, None)]
    else:
        if d.getVar("IMX_SIGN_SRK_ID") not in ("0", "1", "2", "3"):
            errors.append("IMX_SIGN_SRK_ID must be 0, 1, 2 or 3")
        files = []
        for prefix, directory in keydirs:
            public_keys = (d.getVar(prefix + "_SRK_FILES") or "").split()
            if len(public_keys) != 4:
                errors.append("%s_SRK_FILES must list four public keys or certificates" % prefix)
            if prefix != "IMX_SIGN" or not d.getVar("IMX_SIGN_PKCS11_URI"):
                files.append((prefix + "_PRIVATE_KEY", d.getVar(prefix + "_PRIVATE_KEY"), directory))
            files += [(prefix + "_SRK_FILES", path, directory) for path in public_keys]
    for name, path, directory in files:
        path = os.path.join(directory or "", path or "")
        if not os.path.isfile(path) or not os.access(path, os.R_OK) or not os.path.getsize(path):
            errors.append("%s is missing, empty or unreadable: %s" % (name, path))
        elif directory is not None and os.path.commonpath([os.path.realpath(directory), os.path.realpath(path)]) != os.path.realpath(directory):
            errors.append("%s must be inside its signing key directory: %s" % (name, path))
    if errors:
        command = "AHAB_PQC_TYPE=mldsa65 " if d.getVar("IMX_SIGN_PQC_ENABLE") == "1" else ""
        bb.fatal("Invalid AHAB signing keys:\n  " + "\n  ".join(errors) +
                 "\n\nGenerate keys with:\n  " + command + "tools/generate-signing-keys.sh --key-dir <KEY_DIR>\n\n"
                 "Then build with:\n  kas build kas-imx-secure.yml:kas-signing-keys.yml")

def imx_swupdate_key_checksums(d, private=False):
    import os

    names = ['SWUPDATE_CMS_CERT', 'SWUPDATE_AES_FILE']
    if private:
        names.append('SWUPDATE_CMS_KEY')
    return ' '.join('%s:%s' % (d.getVar(name), os.path.isfile(d.getVar(name)))
                    for name in names if d.getVar(name))

def imx_validate_swupdate_keys(d, private=False):
    import os
    import re

    if d.getVar('SWUPDATE_SIGNING') != 'CMS':
        bb.fatal('i.MX update bundles require SWUPDATE_SIGNING = "CMS"')
    names = ['SWUPDATE_CMS_CERT', 'SWUPDATE_AES_FILE']
    if private:
        names.append('SWUPDATE_CMS_KEY')
    for name in names:
        path = d.getVar(name) or ''
        if not os.path.isabs(path) or re.search(r'[\s:]', path):
            bb.fatal('%s must be an absolute path without spaces or colons. '
                     'Run tools/generate-signing-keys.sh and use kas-signing-keys.yml' % name)
        if not os.path.isfile(path) or not os.access(path, os.R_OK) or not os.path.getsize(path):
            bb.fatal('%s is missing, empty or unreadable: %s' % (name, path))
    with open(d.getVar('SWUPDATE_AES_FILE')) as stream:
        content = stream.read()
    if not re.fullmatch(r'key=[0-9a-fA-F]{64}\niv=[0-9a-fA-F]{32}\n?', content):
        bb.fatal('SWUPDATE_AES_FILE must contain key=<64 hex digits> and iv=<32 hex digits>')

addhandler imx_check_signing_flags imx_check_fit_signing_keys
imx_check_signing_flags[eventmask] = "bb.event.ConfigParsed"
imx_check_fit_signing_keys[eventmask] = "bb.event.BuildStarted"

python imx_check_signing_flags() {
    imx_validate_signing_flags(e.data)
    imx_pkcs11_roles(e.data)
}

python imx_check_fit_signing_keys() {
    imx_validate_fit_signing_keys(e.data)
}

def imx_pkcs11_role(d):
    if bb.utils.contains("IMX_FIT_SIGN_ENABLE", "1", True, False, d):
        role = "fit"
    elif bb.data.inherits_class("kernel-modsign", d) or bb.data.inherits_class("module", d):
        role = "modsign"
    elif bb.data.inherits_class("image", d) and bb.utils.contains("DISTRO_FEATURES", "ima", True, False, d):
        role = "ima"
    else:
        return ""
    return bb.utils.contains("IMX_PKCS11_ROLES", role, role, "", d)

IMX_PKCS11_ROLES = "${@imx_pkcs11_roles(d)}"
IMX_PKCS11_ROLE = "${@imx_pkcs11_role(d)}"
IMX_PKCS11_PREPARE = ""
inherit_defer ${@'imx-sign-pkcs11' if d.getVar('IMX_PKCS11_ROLE') else ''}
