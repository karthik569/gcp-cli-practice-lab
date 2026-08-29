# 🔍 Lab 47: Cloud Asset Inventory & Metadata Exports

## 🎯 Objective
Master organization-wide asset discovery and compliance auditing with Cloud Asset Inventory:
1. Search all resources across the project using `gcloud asset search-all-resources`.
2. Search IAM policies across all resource types with `gcloud asset search-all-iam-policies`.
3. Export an entire project asset snapshot into a GCS bucket.
4. Clean up export bucket.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export EXPORT_BUCKET="asset-export-${PROJECT_ID}-$RANDOM"

gcloud services enable cloudasset.googleapis.com
```

---

## 🔎 Step 2: Query Cloud Asset Inventory

### 1. Search All Active Resources in Project
```bash
gcloud asset search-all-resources \
    --scope="projects/${PROJECT_ID}" \
    --query="state:RUNNING OR state:READY" \
    --format="table(name,assetType,location)"
```

### 2. Search IAM Policies Across All Assets
```bash
gcloud asset search-all-iam-policies \
    --scope="projects/${PROJECT_ID}" \
    --query="policy:roles/owner"
```

---

## 📦 Step 3: Export Asset Snapshot to Cloud Storage

```bash
# 1. Create Export Bucket
gcloud storage buckets create "gs://${EXPORT_BUCKET}" --location="us-central1"

# 2. Export Asset Metadata
gcloud asset export \
    --project="$PROJECT_ID" \
    --content-type="RESOURCE" \
    --destination-uri="gs://${EXPORT_BUCKET}/asset-inventory-snapshot.json"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete export bucket
gcloud storage rm --recursive "gs://${EXPORT_BUCKET}"

echo "✅ Lab 47 Teardown Completed Successfully!"
```
