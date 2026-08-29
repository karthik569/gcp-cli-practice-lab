# 💎 Lab 30: AlloyDB for PostgreSQL

## 🎯 Objective
Master Google Cloud's next-generation relational database, AlloyDB for PostgreSQL:
1. Create an **AlloyDB Cluster** with automated backup policies.
2. Provision an **AlloyDB Primary Instance** with custom CPU/RAM.
3. Retrieve connection IP endpoints.
4. Clean up the AlloyDB cluster and instance.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export ALLOYDB_CLUSTER="lab-alloydb-cluster"
export ALLOYDB_INSTANCE="alloydb-primary"
export DB_PASSWORD="AlloyDBStrongPassword123!"

gcloud services enable alloydb.googleapis.com
```

---

## 🚀 Step 2: Create AlloyDB Cluster & Primary Instance

### 1. Create Cluster
```bash
gcloud alloydb clusters create "$ALLOYDB_CLUSTER" \
    --region="$REGION" \
    --password="$DB_PASSWORD" \
    --network="default"
```

### 2. Create Primary Instance (2 vCPU minimal tier)
```bash
gcloud alloydb instances create "$ALLOYDB_INSTANCE" \
    --cluster="$ALLOYDB_CLUSTER" \
    --region="$REGION" \
    --instance-type="PRIMARY" \
    --cpu-count=2
```

---

## 🔍 Step 3: Verification Checklist

```bash
# 1. Describe AlloyDB Cluster
gcloud alloydb clusters describe "$ALLOYDB_CLUSTER" --region="$REGION"

# 2. Describe Primary Instance and retrieve private IP
gcloud alloydb instances describe "$ALLOYDB_INSTANCE" --cluster="$ALLOYDB_CLUSTER" --region="$REGION" --format="json(name,state,ipAddress)"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!CAUTION]
> AlloyDB instances incur compute and storage charges. Always tear down immediately:

```bash
# 1. Delete Primary Instance
gcloud alloydb instances delete "$ALLOYDB_INSTANCE" --cluster="$ALLOYDB_CLUSTER" --region="$REGION" --quiet

# 2. Delete AlloyDB Cluster
gcloud alloydb clusters delete "$ALLOYDB_CLUSTER" --region="$REGION" --quiet

echo "✅ Lab 30 Teardown Completed Successfully!"
```
