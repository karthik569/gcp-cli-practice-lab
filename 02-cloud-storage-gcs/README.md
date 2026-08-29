# 📦 Lab 02: Google Cloud Storage (GCS) Management

## 🎯 Objective
Master modern Google Cloud Storage operations using the unified `gcloud storage` CLI:
1. Create storage buckets with Uniform Bucket-Level Access and encryption.
2. Upload, download, sync, and inspect objects with custom metadata.
3. Enable and test **Object Versioning**.
4. Configure automated **Lifecycle Management** rules (auto-transition to Nearline/Coldline and auto-expire).
5. Generate temporary **Signed URLs** for direct client uploads/downloads without IAM keys.

---

## 🛠️ Step 1: Set Variables & Setup

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
# GCS bucket names must be globally unique
export BUCKET_NAME="lab-gcs-${PROJECT_ID}-$RANDOM"

echo "Using Bucket: gs://${BUCKET_NAME}"
```

---

## 🚀 Step 2: Bucket Creation & Configuration

### 1. Create Bucket with Uniform Bucket-Level Access
```bash
gcloud storage buckets create "gs://${BUCKET_NAME}" \
    --project="$PROJECT_ID" \
    --location="$REGION" \
    --default-storage-class="STANDARD" \
    --uniform-bucket-level-access
```

### 2. Enable Object Versioning
```bash
gcloud storage buckets update "gs://${BUCKET_NAME}" --versioning
```

### 3. Apply Lifecycle Rules
Create a lifecycle JSON rule that:
- Transitions objects older than 30 days to `NEARLINE`
- Deletes non-current versions older than 7 days

```bash
cat << 'EOF' > lifecycle.json
{
  "rule": [
    {
      "action": {"type": "SetStorageClass", "storageClass": "NEARLINE"},
      "condition": {"age": 30, "matchesStorageClass": ["STANDARD"]}
    },
    {
      "action": {"type": "Delete"},
      "condition": {"daysSinceNoncurrentTime": 7}
    }
  ]
}
EOF

gcloud storage buckets update "gs://${BUCKET_NAME}" --lifecycle-file=lifecycle.json
rm -f lifecycle.json
```

---

## 📂 Step 3: Object Operations & Versioning Test

### 1. Upload Files with Custom Metadata
```bash
# Create dummy files
echo "Hello from GCP Lab version 1" > sample.txt
echo "Confidential log file" > app.log

# Upload with custom metadata header
gcloud storage cp sample.txt "gs://${BUCKET_NAME}/docs/sample.txt" \
    --custom-metadata="author=termux-user,environment=lab"

gcloud storage cp app.log "gs://${BUCKET_NAME}/logs/app.log"
```

### 2. Test Object Versioning
```bash
# Overwrite file with version 2
echo "Hello from GCP Lab version 2 (updated)" > sample.txt
gcloud storage cp sample.txt "gs://${BUCKET_NAME}/docs/sample.txt"

# List all versions including historical generations
gcloud storage objects list "gs://${BUCKET_NAME}/docs/sample.txt" --versions
```

### 3. Sync a Directory
```bash
mkdir -p ./local_sync_folder
echo "Asset 1" > ./local_sync_folder/asset1.txt
echo "Asset 2" > ./local_sync_folder/asset2.txt

# Sync local directory to bucket
gcloud storage rsync -r ./local_sync_folder "gs://${BUCKET_NAME}/assets/"
```

---

## 🔗 Step 4: Generate Signed URLs (Temporary Access)

Generate a time-limited signed URL allowing download without Google authentication (valid for 15 minutes):

```bash
# Generate a signed GET URL
gcloud storage sign-url "gs://${BUCKET_NAME}/docs/sample.txt" \
    --duration=15m
```

---

## 🔍 Verification Checklist

```bash
# 1. Describe bucket metadata, lifecycle, and versioning state
gcloud storage buckets describe "gs://${BUCKET_NAME}" --format="json(name,location,versioning,lifecycle)"

# 2. View object metadata
gcloud storage objects describe "gs://${BUCKET_NAME}/docs/sample.txt"

# 3. Read object content directly from CLI
gcloud storage cat "gs://${BUCKET_NAME}/docs/sample.txt"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Recursively delete all objects, historical versions, and the bucket itself
gcloud storage rm --recursive "gs://${BUCKET_NAME}"

# Clean up local temporary files
rm -rf sample.txt app.log ./local_sync_folder

echo "✅ Lab 02 Teardown Completed Successfully!"
```
