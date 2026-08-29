# ⚡ Lab 29: Cloud Bigtable (High-Throughput NoSQL)

## 🎯 Objective
Master Google Cloud Bigtable management:
1. Provision a development-type **Cloud Bigtable Instance**.
2. Create Bigtable tables and define **Column Families** with GC (Garbage Collection) rules.
3. Inspect Bigtable clusters and storage allocations.
4. Safely decommission the Bigtable instance.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export ZONE="us-central1-a"
export BIGTABLE_INSTANCE="telemetry-bigtable"
export BIGTABLE_TABLE="sensor-readings"

gcloud services enable bigtable.googleapis.com
```

---

## 🚀 Step 2: Provision Bigtable Instance

Create a cost-effective `DEVELOPMENT` type instance:

```bash
gcloud bigtable instances create "$BIGTABLE_INSTANCE" \
    --display-name="Sensor Telemetry DB" \
    --instance-type=DEVELOPMENT \
    --cluster-config="id=telemetry-cluster,zone=${ZONE}"
```

---

## 📊 Step 3: Create Tables & Column Families

### 1. Create Table with Column Family
```bash
gcloud bigtable instances tables create "$BIGTABLE_TABLE" \
    --instance="$BIGTABLE_INSTANCE" \
    --column-families="metrics,metadata"
```

### 2. Update Column Family GC Rule (Retain max 3 versions)
```bash
gcloud bigtable instances tables update "$BIGTABLE_TABLE" \
    --instance="$BIGTABLE_INSTANCE" \
    --column-families="metrics=max-versions:3"
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. List Bigtable tables
gcloud bigtable instances tables list --instance="$BIGTABLE_INSTANCE"

# 2. Describe table schema and column families
gcloud bigtable instances tables describe "$BIGTABLE_TABLE" --instance="$BIGTABLE_INSTANCE"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!CAUTION]
> Bigtable instances have hourly node/cluster costs. Always delete when done:

```bash
gcloud bigtable instances delete "$BIGTABLE_INSTANCE" --quiet

echo "✅ Lab 29 Teardown Completed Successfully!"
```
