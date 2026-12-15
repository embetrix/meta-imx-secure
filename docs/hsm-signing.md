# HSM signing

[Back to README](../README.md)

## Hardware HSM setup

Export the four SRK public keys as `srk0.pub` through `srk3.pub` into `IMX_SIGN_KEYDIR`. Keep this directory separate from keys managed by `tools/generate-signing-keys.sh`.

Set these values in your build configuration:

```bitbake
IMX_SIGN_ENABLE = "1"
IMX_SIGN_KEYDIR = "/opt/hsm/signing/ahab"
IMX_SIGN_SRK_FILES = "srk0.pub srk1.pub srk2.pub srk3.pub"
IMX_SIGN_SRK_ID = "0"
IMX_SIGN_PKCS11_URI = "pkcs11:token=boot-signing;object=srk0;id=%01;type=private"
IMX_SIGN_PKCS11_MODULE = "/opt/hsm/lib/vendor-pkcs11.so"
IMX_SIGN_PKCS11_PIN_FILE = "/run/secrets/ahab-hsm-pin"

# Optional HSM key for FIT signing
FIT_SIGN_ALG = "rsa3072"
IMX_FIT_SIGN_CERT = "/opt/hsm/signing/fit.crt"
SIGNING_PKCS11_URI[fit] = "pkcs11:token=boot-signing;object=fit;type=private?pin-source=file:/run/secrets/fit-pin"
SIGNING_PKCS11_MODULE[fit] = "/opt/hsm/lib/vendor-pkcs11.so"

# Optional kernel module and IMA/EVM keys
MODSIGN_X509 = "/opt/hsm/signing/modsign.crt"
SIGNING_PKCS11_URI[modsign] = "pkcs11:token=boot-signing;object=modsign;type=private?pin-source=file:/run/secrets/modsign-pin"
SIGNING_PKCS11_MODULE[modsign] = "/opt/hsm/lib/vendor-pkcs11.so"
IMA_EVM_X509 = "/opt/hsm/signing/ima.der"
SIGNING_PKCS11_URI[ima] = "pkcs11:token=boot-signing;object=ima;type=private?pin-source=file:/run/secrets/ima-pin"
SIGNING_PKCS11_MODULE[ima] = "/opt/hsm/lib/vendor-pkcs11.so"
```

Use PEM certificates for FIT and kernel modules and a DER certificate for IMA/EVM. To use a local key, omit that role's HSM settings and keep the matching local certificate.

Use the HSM vendor's PKCS#11 library for the build host. Put only the PIN in the PIN file and restrict access to the build user. Container builds need access to the library, key directory, PIN file and HSM.

## Optional: use a PEM key reference

To use a PEM key reference, leave `IMX_SIGN_PKCS11_URI` empty and set `IMX_SIGN_PRIVATE_KEY` and `IMX_SIGN_PKCS11_MODULE` instead. Keep the PIN file setting. Create a reference with the provider's [uri2pem.py tool](https://github.com/openssl-projects/pkcs11-provider/blob/main/tools/uri2pem.py):

```sh
python3 uri2pem.py \
    'pkcs11:token=boot-signing;object=srk0;id=%01;type=private' \
    --out /opt/hsm/signing/ahab/srk0.pem
```

For SoftHSM, set `IMX_SIGN_PKCS11_MODULE = "softhsm"`.

## SoftHSM example

Install SoftHSM, OpenSC (`pkcs11-tool`), OpenSSL and `pkcs11-provider` on the host. Run the helper from the layer directory.

```sh
tools/generate-softhsm-keys.py
```

The script creates four AHAB keys, a module key and an IMA/EVM key using ECDSA P-384, plus an RSA-3072 FIT key.

- `imx-softhsm-keys/`: token store, AHAB public keys, certificates, config and random user and SO PIN files
- `kas-softhsm-keys.yml`: signing settings for the build

Existing outputs are never overwritten. Use `--help` for key types and paths.

If `kas-signing-keys.yml` is missing, run `tools/generate-signing-keys.sh` for the remaining keys. Keep the SoftHSM fragment last. It disables AHAB PQC signing.

```sh
kas build kas-imx-secure.yml:kas-signing-keys.yml:kas-softhsm-keys.yml
```

## AHAB limitations

- ECDSA and RSA-PSS only, with SHA-256, SHA-384 or SHA-512. ML-DSA needs local key files
- URIs need `type=private`, `token` or `serial`, and `object` or `id`. No query parameters or embedded PINs
- The HSM key must match the public key selected by `IMX_SIGN_SRK_ID`
- PEM references must stay inside `IMX_SIGN_KEYDIR`, with no `;` or `=` in their paths

Continue with [building images](building-images.md#3-select-the-machine-and-profile). See [AHAB provisioning](ahab-provisioning.md) for SRK fuse setup.
