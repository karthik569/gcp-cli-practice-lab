# 🔑 Lab 23: Cloud Storage with Customer-Managed Encryption Keys (CMEK)

## 🎯 Objective
Master data encryption at rest using Google Cloud Key Management Service (Cloud KMS) and Customer-Managed Encryption Keys (CMEK):
1. Create a Cloud KMS **KeyRing** and **CryptoKey**.
2. Grant the Cloud Storage Service Agent cryptographic encryption/decryption rights.
3. Provision a **CMEK-encrypted GCS Bucket**.
4. Upload an object and verify KMS key association.
5. Decommission the encrypted bucket and schedule key destruction.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export KEYRING_NAME="cmek-lab-keyring"
export KEY_NAME="gcs-cmek-key"
export BUCKET_NAME="cmek-protected-bucket-${PROJECT_ID}-$RANDOM"

gcloud services enable \
    kms.googleapis.com \
    storage.googleapis.com
```

---

## 🚀 Step 2: Create KMS KeyRing & Key

### 1. Create KeyRing
```bash
gcloud kms keyrings create "$KEYRING_NAME" --location="$REGION"
```

### 2. Create CryptoKey
```bash
gcloud kms keys create "$KEY_NAME" \
    --location="$REGION" \
    --keyring="$KEYRING_NAME" \
    --purpose="encryption" \
    --rotation-period="90d"
```

### 3. Grant GCS Service Agent KMS Decrypter/Encrypter Permissions
```bash
export GCS_SA=$(gcloud storage service-agent)
export KEY_RESOURCE="projects/${PROJECT_ID}/locations/${REGION}/keyRings/${KEYRING_NAME}/cryptoKeys/${KEY_NAME}"

gcloud kms keys add-iam-policy-binding "$KEY_NAME" \
    --location="$REGION" \
    --keyring="$KEYRING_NAME" \
    --member="serviceAccount:${GCS_SA}" \
    --role="roles/cloudkms.cryptoKeyEncrypterDecrypter"
```

---

## 📦 Step 3: Create CMEK-Encrypted Bucket & Test

### 1. Create Bucket with Default KMS Key
```bash
gcloud storage buckets create "gs://${BUCKET_NAME}" \
    --location="$REGION" \
    --default-encryption-key="$KEY_RESOURCE"
```

### 2. Upload Object and Verify CMEK Metadata
```bash
echo "Sensitive customer data protected by CMEK" > classified.txt
gcloud storage cp classified.txt "gs://${BUCKET_NAME}/classified.txt"
rm -f classified.txt

# Inspect object encryption
gcloud storage objects describe "gs://${BUCKET_NAME}/classified.txt" --format="value(kmsKeyName)"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete all encrypted objects and bucket
gcloud storage rm --recursive "gs://${BUCKET_NAME}"

# 2. Schedule KMS CryptoKey destruction
gcloud kms keys versions destroy 1 \
    --location="$REGION" \
    --keyring="$KEYRING_NAME" \
    --key="$KEY_NAME" \
    --quiet

echo "✅ Lab 23 Teardown Completed Successfully!"
```
