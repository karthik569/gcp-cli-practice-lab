# 🌐 Lab 28: Cloud Spanner (Globally Distributed SQL)

## 🎯 Objective
Master Google Cloud Spanner enterprise distributed database operations:
1. Provision a minimal **Cloud Spanner Instance** using 100 Processing Units (PU).
2. Create a Spanner Database with a DDL table schema.
3. Insert records and execute SQL queries via `gcloud spanner databases execute-sql`.
4. Decommission Spanner instances to prevent hourly compute charges.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export SPANNER_INSTANCE="lab-spanner-inst"
export SPANNER_DB="finance-db"

gcloud services enable spanner.googleapis.com
```

---

## 🚀 Step 2: Create Instance & Database

### 1. Create Spanner Instance (100 Processing Units)
```bash
gcloud spanner instances create "$SPANNER_INSTANCE" \
    --config="regional-us-central1" \
    --description="Lab Spanner Instance" \
    --processing-units=100
```

### 2. Create Database with DDL Schema
```bash
gcloud spanner databases create "$SPANNER_DB" \
    --instance="$SPANNER_INSTANCE" \
    --ddl='CREATE TABLE Users (
        UserId STRING(36) NOT NULL,
        FullName STRING(100),
        Balance NUMERIC
    ) PRIMARY KEY (UserId)'
```

---

## 💾 Step 3: Insert Data & Execute SQL Queries

### 1. Insert Data via SQL DML
```bash
gcloud spanner databases execute-sql "$SPANNER_DB" \
    --instance="$SPANNER_INSTANCE" \
    --sql="INSERT INTO Users (UserId, FullName, Balance) VALUES ('u101', 'Alice Green', 1500.50)"
```

### 2. Query Data
```bash
gcloud spanner databases execute-sql "$SPANNER_DB" \
    --instance="$SPANNER_INSTANCE" \
    --sql="SELECT * FROM Users WHERE Balance > 1000"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!CAUTION]
> Cloud Spanner instances carry hourly compute processing unit charges. Delete immediately after testing:

```bash
gcloud spanner instances delete "$SPANNER_INSTANCE" --quiet

echo "✅ Lab 28 Teardown Completed Successfully!"
```
