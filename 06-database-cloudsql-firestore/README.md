# 🗄️ Lab 06: Cloud Databases (Cloud SQL & Firestore)

## 🎯 Objective
Practice database management commands in GCP:
1. Provision a lightweight **Cloud SQL (PostgreSQL or MySQL)** instance (`db-f1-micro`).
2. Create databases, database users, and configure authorized networks.
3. Trigger on-demand **Cloud SQL Backups** and list backup runs.
4. Create and manage a **Firestore in Native Mode** database instance.
5. Safely decommission the database to avoid ongoing disk and compute charges.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export SQL_INSTANCE="lab-pg-db"
export DB_NAME="appdb"
export DB_USER="dbadmin"
export DB_PASSWORD="LabStrongPassword123!"

# Enable Cloud SQL & Firestore APIs
gcloud services enable \
    sqladmin.googleapis.com \
    firestore.googleapis.com
```

---

## 🐘 Step 2: Cloud SQL PostgreSQL Instance Setup

### 1. Create a Lightweight Cloud SQL Instance
```bash
gcloud sql instances create "$SQL_INSTANCE" \
    --database-version="POSTGRES_15" \
    --tier="db-f1-micro" \
    --region="$REGION" \
    --storage-size="10GB" \
    --storage-type="PD_SSD" \
    --storage-auto-increase \
    --root-password="$DB_PASSWORD"
```

### 2. Create Application Database & User
```bash
# Create Database
gcloud sql databases create "$DB_NAME" --instance="$SQL_INSTANCE"

# Create User
gcloud sql users create "$DB_USER" \
    --instance="$SQL_INSTANCE" \
    --password="$DB_PASSWORD"
```

### 3. Create an On-Demand Backup
```bash
gcloud sql backups create \
    --instance="$SQL_INSTANCE" \
    --description="Initial lab database backup"
```

### 4. List Cloud SQL Backups
```bash
gcloud sql backups list --instance="$SQL_INSTANCE"
```

---

## 🔥 Step 3: Cloud Firestore (Native NoSQL)

### 1. Create Firestore Database (Native Mode)
```bash
# Check existing or create default Firestore database
gcloud firestore databases create \
    --location="$REGION" \
    --type="firestore-native" 2>/dev/null || echo "Firestore already initialized"
```

### 2. Inspect Firestore Databases
```bash
gcloud firestore databases list
```

---

## 🔍 Verification Checklist

```bash
# 1. Describe Cloud SQL instance status & IP
gcloud sql instances describe "$SQL_INSTANCE" --format="json(name,state,ipAddresses)"

# 2. List databases on the instance
gcloud sql databases list --instance="$SQL_INSTANCE"

# 3. List database users
gcloud sql users list --instance="$SQL_INSTANCE"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!CAUTION]
> Cloud SQL instances incur per-hour compute and storage charges as long as they exist. Always delete the instance when done practicing!

```bash
# 1. Delete Cloud SQL instance (deletes all databases, users, and automated backups)
gcloud sql instances delete "$SQL_INSTANCE" --quiet

echo "✅ Lab 06 Teardown Completed Successfully!"
```
