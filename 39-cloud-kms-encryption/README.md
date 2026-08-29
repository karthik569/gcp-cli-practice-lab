# 🔐 Lab 39: Cloud KMS (Envelope & File Encryption)

## 🎯 Objective
Master symmetric encryption and decryption using Google Cloud KMS CLI:
1. Create a dedicated Cloud KMS **KeyRing** and **CryptoKey**.
2. Encrypt local plaintext files directly into ciphertext via `gcloud kms encrypt`.
3. Decrypt ciphertext back to verified plaintext with `gcloud kms decrypt`.
4. Perform key version rotation and schedule destruction.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="global"
export KEYRING_NAME="app-security-keyring"
export KEY_NAME="file-encryptor-key"

gcloud services enable kms.googleapis.com
```

---

## 🔑 Step 2: Create KeyRing & CryptoKey

```bash
# 1. Create KeyRing
gcloud kms keyrings create "$KEYRING_NAME" --location="$REGION"

# 2. Create Symmetric CryptoKey
gcloud kms keys create "$KEY_NAME" \
    --location="$REGION" \
    --keyring="$KEYRING_NAME" \
    --purpose="encryption"
```

---

## 🔒 Step 3: Encrypt & Decrypt Local Files

### 1. Create Plaintext File
```bash
echo "CONFIDENTIAL: Database Credentials for Production Cluster 2026" > secret_data.txt
```

### 2. Encrypt File
```bash
gcloud kms encrypt \
    --location="$REGION" \
    --keyring="$KEYRING_NAME" \
    --key="$KEY_NAME" \
    --plaintext-file="secret_data.txt" \
    --ciphertext-file="secret_data.txt.enc"

echo "Encrypted Ciphertext size: $(wc -c < secret_data.txt.enc) bytes"
```

### 3. Decrypt File
```bash
gcloud kms decrypt \
    --location="$REGION" \
    --keyring="$KEYRING_NAME" \
    --key="$KEY_NAME" \
    --ciphertext-file="secret_data.txt.enc" \
    --plaintext-file="decrypted_data.txt"

# Verify content matches
cat decrypted_data.txt
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Schedule destruction of key version 1
gcloud kms keys versions destroy 1 \
    --location="$REGION" \
    --keyring="$KEYRING_NAME" \
    --key="$KEY_NAME" \
    --quiet

# 2. Delete local files
rm -f secret_data.txt secret_data.txt.enc decrypted_data.txt

echo "✅ Lab 39 Teardown Completed Successfully!"
```
