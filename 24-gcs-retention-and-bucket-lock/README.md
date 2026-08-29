# 🔒 Lab 24: GCS Retention Policies & Object Holds

## 🎯 Objective
Master data governance, compliance, and WORM (Write Once, Read Many) storage in GCS:
1. Create a storage bucket with an unlocked **Retention Policy** (minimum retention duration).
2. Apply and release **Temporary Object Holds** (preventing deletion during legal audits).
3. Test deletion prevention on protected objects.
4. Clean up retention policies and remove buckets.

---

## 🛠️ Step 1: Set Variables & Setup

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export BUCKET_NAME="retention-lab-${PROJECT_ID}-$RANDOM"
```

---

## 🚀 Step 2: Create Bucket & Configure Retention Period

### 1. Create Bucket
```bash
gcloud storage buckets create "gs://${BUCKET_NAME}" --location="$REGION"
```

### 2. Set 60-Second Retention Policy (Unlocked for practice safety)
```bash
# Set retention policy to 60 seconds
gcloud storage buckets update "gs://${BUCKET_NAME}" --retention-period=60s
```

---

## 🛑 Step 3: Test Retention & Object Holds

### 1. Upload Compliance File
```bash
echo "Financial record 2026" > audit_record.csv
gcloud storage cp audit_record.csv "gs://${BUCKET_NAME}/audit_record.csv"
rm -f audit_record.csv
```

### 2. Attempt Immediate Deletion (Should Fail due to retention policy)
```bash
# This command will return an error because the retention period has not elapsed
gcloud storage rm "gs://${BUCKET_NAME}/audit_record.csv" || echo "🔒 Deletion successfully blocked by retention policy!"
```

### 3. Place a Temporary Legal Hold
```bash
# Place hold
gcloud storage objects update "gs://${BUCKET_NAME}/audit_record.csv" --temporary-hold

# Check hold state
gcloud storage objects describe "gs://${BUCKET_NAME}/audit_record.csv" --format="value(temporaryHold)"

# Release hold
gcloud storage objects update "gs://${BUCKET_NAME}/audit_record.csv" --no-temporary-hold
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Clear retention policy from bucket
gcloud storage buckets update "gs://${BUCKET_NAME}" --clear-retention-period

# 2. Wait a few seconds for retention expiration if needed, then delete bucket
sleep 5
gcloud storage rm --recursive "gs://${BUCKET_NAME}"

echo "✅ Lab 24 Teardown Completed Successfully!"
```
