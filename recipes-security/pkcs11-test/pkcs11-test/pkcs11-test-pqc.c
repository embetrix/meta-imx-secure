// SPDX-License-Identifier: MIT
// Copyright (C) 2026 Embetrix Embedded Systems Solutions <ayoub.zaki@embetrix.com>

// pkcs11-tool 0.27.1 lacks KEM commands and passes ML-DSA parameters OP-TEE rejects
#include <dlfcn.h>
#include <errno.h>
#include <pkcs11.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>

#define COUNT(a) (sizeof(a) / sizeof((a)[0]))

struct algorithm {
    const char *name;
    CK_MECHANISM_TYPE keygen;
    CK_ULONG parameter;
    CK_ULONG output_len;
};

static const struct algorithm algorithms[] = {
    { "ml-dsa-44", CKM_ML_DSA_KEY_PAIR_GEN, CKP_ML_DSA_44, 2420 },
    { "ml-dsa-65", CKM_ML_DSA_KEY_PAIR_GEN, CKP_ML_DSA_65, 3309 },
    { "ml-dsa-87", CKM_ML_DSA_KEY_PAIR_GEN, CKP_ML_DSA_87, 4627 },
    { "ml-kem-512", CKM_ML_KEM_KEY_PAIR_GEN, CKP_ML_KEM_512, 768 },
    { "ml-kem-768", CKM_ML_KEM_KEY_PAIR_GEN, CKP_ML_KEM_768, 1088 },
    { "ml-kem-1024", CKM_ML_KEM_KEY_PAIR_GEN, CKP_ML_KEM_1024, 1568 },
};

static CK_FUNCTION_LIST_3_2_PTR p11;
static CK_SESSION_HANDLE session;

static int check(const char *name, CK_RV result, CK_RV expected)
{
    if (result == expected)
        return 0;
    fprintf(stderr, "%s returned 0x%lx, expected 0x%lx\n", name, result, expected);
    return 1;
}

#define CALL(fn, ...) do { \
    if (!p11->fn) { \
        fprintf(stderr, "Missing " #fn "\n"); \
        return 1; \
    } \
    if (check(#fn, p11->fn(__VA_ARGS__), CKR_OK)) \
        return 1; \
} while (0)

static int test_signature(CK_OBJECT_HANDLE pub, CK_OBJECT_HANDLE priv, CK_ULONG expected)
{
    CK_MECHANISM mech = { CKM_ML_DSA, NULL, 0 };
    CK_BYTE data[4096], signature[4627];
    CK_ULONG len = sizeof(signature);

    if (fread(data, 1, sizeof(data), stdin) != sizeof(data)) {
        fprintf(stderr, "Cannot read test message\n");
        return 1;
    }
    CALL(C_SignInit, session, &mech, priv);
    CALL(C_Sign, session, data, sizeof(data), signature, &len);
    if (len != expected) {
        fprintf(stderr, "Unexpected signature length %lu\n", len);
        return 1;
    }
    CALL(C_VerifyInit, session, &mech, pub);
    CALL(C_Verify, session, data, sizeof(data), signature, len);
    data[0] ^= 1;
    CALL(C_VerifyInit, session, &mech, pub);
    return check("C_Verify on changed data",
                 p11->C_Verify(session, data, sizeof(data), signature, len),
                 CKR_SIGNATURE_INVALID);
}

static int test_kem(CK_OBJECT_HANDLE pub, CK_OBJECT_HANDLE priv, CK_ULONG expected)
{
    CK_MECHANISM mech = { CKM_ML_KEM, NULL, 0 };
    CK_BYTE ciphertext[1568], sent[32], received[32];
    CK_ULONG len = sizeof(ciphertext), secret_len = sizeof(sent);
    CK_OBJECT_CLASS class = CKO_SECRET_KEY;
    CK_KEY_TYPE type = CKK_GENERIC_SECRET;
    CK_BBOOL yes = CK_TRUE, no = CK_FALSE;
    // Only the temporary shared secrets can be read for comparison
    CK_ATTRIBUTE attrs[] = {
        { CKA_CLASS, &class, sizeof(class) },
        { CKA_KEY_TYPE, &type, sizeof(type) },
        { CKA_TOKEN, &no, sizeof(no) },
        { CKA_SENSITIVE, &no, sizeof(no) },
        { CKA_EXTRACTABLE, &yes, sizeof(yes) },
        { CKA_VALUE_LEN, &secret_len, sizeof(secret_len) },
    };
    CK_OBJECT_HANDLE enc, dec;
    CK_ATTRIBUTE enc_value = { CKA_VALUE, sent, sizeof(sent) };
    CK_ATTRIBUTE dec_value = { CKA_VALUE, received, sizeof(received) };

    CALL(C_EncapsulateKey, session, &mech, pub, attrs, COUNT(attrs), ciphertext, &len, &enc);
    if (len != expected) {
        fprintf(stderr, "Unexpected ciphertext length %lu\n", len);
        return 1;
    }
    CALL(C_DecapsulateKey, session, &mech, priv, attrs, COUNT(attrs), ciphertext, len, &dec);
    CALL(C_GetAttributeValue, session, enc, &enc_value, 1);
    CALL(C_GetAttributeValue, session, dec, &dec_value, 1);
    if (enc_value.ulValueLen != sizeof(sent) || dec_value.ulValueLen != sizeof(received) ||
        memcmp(sent, received, sizeof(sent))) {
        fprintf(stderr, "Expected matching 32-byte shared secrets\n");
        return 1;
    }
    return 0;
}

static int test_keypair(const struct algorithm *alg)
{
    CK_MECHANISM mech = { alg->keygen, NULL, 0 };
    CK_ULONG param = alg->parameter;
    int sign = alg->keygen == CKM_ML_DSA_KEY_PAIR_GEN;
    CK_BBOOL yes = CK_TRUE, no = CK_FALSE;
    CK_ATTRIBUTE public_attrs[] = {
        { CKA_PARAMETER_SET, &param, sizeof(param) },
        { CKA_TOKEN, &no, sizeof(no) },
        { sign ? CKA_VERIFY : CKA_ENCAPSULATE, &yes, sizeof(yes) },
    };
    CK_ATTRIBUTE private_attrs[] = {
        { CKA_PARAMETER_SET, &param, sizeof(param) },
        { CKA_TOKEN, &no, sizeof(no) },
        { CKA_PRIVATE, &yes, sizeof(yes) },
        { CKA_SENSITIVE, &yes, sizeof(yes) },
        { CKA_EXTRACTABLE, &no, sizeof(no) },
        { sign ? CKA_SIGN : CKA_DECAPSULATE, &yes, sizeof(yes) },
    };
    CK_OBJECT_HANDLE pub, priv;

    CALL(C_Login, session, CKU_USER, (CK_UTF8CHAR_PTR)"", 0);
    CALL(C_GenerateKeyPair, session, &mech, public_attrs, COUNT(public_attrs),
         private_attrs, COUNT(private_attrs), &pub, &priv);
    if (sign)
        return test_signature(pub, priv, alg->output_len);
    return test_kem(pub, priv, alg->output_len);
}

int main(int argc, char **argv)
{
    CK_VERSION version = { 3, 2 };
    CK_INTERFACE_PTR interface = NULL;
    CK_FLAGS flags = CKF_SERIAL_SESSION | CKF_RW_SESSION;
    const struct algorithm *alg = NULL;
    char *end;

    if (argc != 4) {
        fprintf(stderr, "Usage: pkcs11-test-pqc MODULE SLOT ALGORITHM\n");
        return 2;
    }
    errno = 0;
    CK_SLOT_ID slot = strtoul(argv[2], &end, strncasecmp(argv[2], "0x", 2) ? 10 : 16);
    if (errno || end == argv[2] || *end || argv[2][0] == '-') {
        fprintf(stderr, "Invalid slot %s\n", argv[2]);
        return 2;
    }
    for (size_t i = 0; i < COUNT(algorithms); i++)
        if (!strcmp(argv[3], algorithms[i].name))
            alg = &algorithms[i];
    if (!alg) {
        fprintf(stderr, "Unknown algorithm %s\n", argv[3]);
        return 2;
    }

    void *module = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    if (!module) {
        fprintf(stderr, "%s\n", dlerror());
        return 1;
    }
    typeof(&C_GetInterface) get_interface = dlsym(module, "C_GetInterface");
    if (!get_interface || get_interface(NULL, &version, &interface, 0) != CKR_OK ||
        !interface || !interface->pFunctionList) {
        fprintf(stderr, "Missing PKCS#11 3.2 interface in %s\n", argv[1]);
        return 1;
    }
    p11 = interface->pFunctionList;
    if (p11->version.major != 3 || p11->version.minor != 2 ||
        !p11->C_OpenSession || !p11->C_CloseSession || !p11->C_Finalize) {
        fprintf(stderr, "Invalid PKCS#11 3.2 interface in %s\n", argv[1]);
        return 1;
    }
    CALL(C_Initialize, NULL);
    CK_RV rv = p11->C_OpenSession(slot, flags, NULL, NULL, &session);
    int failed = check("C_OpenSession", rv, CKR_OK);
    if (!failed) {
        failed = test_keypair(alg);
        // Closing the session drops the key pair and any shared secrets
        failed |= check("C_CloseSession", p11->C_CloseSession(session), CKR_OK);
    }
    failed |= check("C_Finalize", p11->C_Finalize(NULL), CKR_OK);
    dlclose(module);
    return failed;
}
