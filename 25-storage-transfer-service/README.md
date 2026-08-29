# 🚚 Lab 25: Storage Transfer Service (Large-Scale Data Migration)

## 🎯 Objective
Master automated, high-scale cloud-to-cloud data migration:
1. Provision source and destination GCS buckets.
2. Grant Storage Transfer Service permissions.
3. Create and trigger a **Storage Transfer Job** via `gcloud transfer jobs`.
4. Monitor transfer operations and verify replicated objects.
5. Decommission transfer jobs and test buckets.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export SRC_BUCKET="sts-src-${PROJECT_ID}-$RANDOM"
export DST_BUCKET="sts-dst-${PROJECT_ID}-$RANDOM"

gcloud services enable storagetransfer.googleapis.com
```

---

## 🚀 Step 2: Create Buckets & Seed Source Data

```bash
# Create source and destination buckets
gcloud storage buckets create "gs://${SRC_BUCKET}" --location="$REGION"
gcloud storage buckets create "gs://${DST_BUCKET}" --location="$REGION"

# Populate source data
echo "Data Block Alpha" > data1.bin
echo "Data Block Beta" > data2.bin
gcloud storage cp data1.bin "gs://${SRC_BUCKET}/data1.bin"
gcloud storage cp data2.bin "gs://${SRC_BUCKET}/data2.bin"
rm -f data1.bin data2.bin
```

---

## 📦 Step 3: Create & Run Storage Transfer Job

```bash
# 1. Authorize Storage Transfer Service Account
export STS_SA=$(gcloud transfer service-account get --format="value(accountEmail)")
gcloud storage buckets add-iam-policy-binding "gs://${SRC_BUCKET}" --member="serviceAccount:${STS_SA}" --role="roles/storage.objectViewer"
gcloud storage buckets add-iam-policy-binding "gs://${DST_BUCKET}" --member="serviceAccount:${STS_SA}" --role="roles/storage.admin"

# 2. Create one-time transfer job
gcloud transfer jobs create \
    "gs://${SRC_BUCKET}" \
    "gs://${DST_BUCKET}" \
    --name="termux-migration-job" \
    --description="Sync test data between buckets"
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. List transfer operations
gcloud transfer operations list

# 2. Verify objects replicated to destination bucket
gcloud storage ls "gs://${DST_BUCKET}/"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Transfer Job
gcloud transfer jobs delete termux-migration-job --quiet

# 2. Delete Buckets
gcloud storage rm --recursive "gs://${SRC_BUCKET}"
gcloud storage rm --recursive "gs://${DST_BUCKET}"

echo "✅ Lab 25 Teardown Completed Successfully!"
```
