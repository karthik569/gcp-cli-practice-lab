# 🔐 Lab 01: IAM & Security Management

## 🎯 Objective
Practice Identity and Access Management (IAM) and Secret Management via `gcloud`:
1. Create and manage dedicated Service Accounts (least privilege principle).
2. Create Custom IAM Roles with fine-grained permissions.
3. Bind IAM roles to identities at project level.
4. Practice **Service Account Impersonation** (temporary token generation without static keys).
5. Securely store, read, and grant access to sensitive credentials using **Secret Manager**.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
# Set your active Project & Region
export PROJECT_ID=$(gcloud config get-value project)
export SA_NAME="app-backend-sa"
export SA_EMAIL="${SA_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
export CUSTOM_ROLE_ID="storageLogViewer"
export SECRET_NAME="database-api-key"

# Enable required APIs
gcloud services enable \
    iam.googleapis.com \
    secretmanager.googleapis.com
```

---

## 🚀 Step 2: Service Accounts & Custom Roles

### 1. Create a Service Account
```bash
gcloud iam service-accounts create "$SA_NAME" \
    --description="Service account for backend microservice" \
    --display-name="App Backend SA"
```

### 2. Create a Custom IAM Role
Create a custom role with only specific read permissions for Storage and Logging:
```bash
gcloud iam roles create "$CUSTOM_ROLE_ID" \
    --project="$PROJECT_ID" \
    --title="Storage and Log Viewer" \
    --description="Allows viewing GCS buckets and reading Cloud Logs" \
    --permissions="storage.buckets.get,storage.buckets.list,storage.objects.get,storage.objects.list,logging.logs.list" \
    --stage="GA"
```

### 3. Bind Role to Service Account
```bash
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member="serviceAccount:${SA_EMAIL}" \
    --role="projects/${PROJECT_ID}/roles/${CUSTOM_ROLE_ID}"
```

---

## 🔑 Step 3: Service Account Impersonation (Zero Key File Management)

Instead of downloading static JSON key files (a security risk), grant your current user permission to impersonate the service account:

```bash
# Get your current user email
export USER_EMAIL=$(gcloud config get-value account)

# Grant Service Account Token Creator role to your user
gcloud iam service-accounts add-iam-policy-binding "$SA_EMAIL" \
    --member="user:${USER_EMAIL}" \
    --role="roles/iam.serviceAccountTokenCreator"

# Test running a command directly AS the service account
gcloud storage buckets list --impersonate-service-account="$SA_EMAIL"
```

---

## 🔒 Step 4: Secret Manager Operations

### 1. Create a Secret
```bash
gcloud secrets create "$SECRET_NAME" \
    --replication-policy="automatic" \
    --labels="env=dev,tier=backend"
```

### 2. Add Secret Version (Secret Payload)
```bash
echo -n "super-secure-production-database-password-2026" | \
    gcloud secrets versions add "$SECRET_NAME" --data-file=-
```

### 3. Grant Service Account Access to the Secret
```bash
gcloud secrets add-iam-policy-binding "$SECRET_NAME" \
    --member="serviceAccount:${SA_EMAIL}" \
    --role="roles/secretmanager.secretAccessor"
```

### 4. Access Secret Payload
```bash
# Access the latest version payload
gcloud secrets versions access latest --secret="$SECRET_NAME"
```

---

## 🔍 Verification Checklist

```bash
# 1. Verify Service Account exists
gcloud iam service-accounts describe "$SA_EMAIL"

# 2. Verify Custom Role permissions
gcloud iam roles describe "$CUSTOM_ROLE_ID" --project="$PROJECT_ID"

# 3. Verify Secret versions
gcloud secrets versions list "$SECRET_NAME"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

Run these commands to remove all resources created in this lab:

```bash
# 1. Remove IAM policy binding from project
gcloud projects remove-iam-policy-binding "$PROJECT_ID" \
    --member="serviceAccount:${SA_EMAIL}" \
    --role="projects/${PROJECT_ID}/roles/${CUSTOM_ROLE_ID}"

# 2. Delete Secret
gcloud secrets delete "$SECRET_NAME" --quiet

# 3. Delete Custom Role
gcloud iam roles delete "$CUSTOM_ROLE_ID" --project="$PROJECT_ID" --quiet

# 4. Delete Service Account
gcloud iam service-accounts delete "$SA_EMAIL" --quiet

echo "✅ Lab 01 Teardown Completed Successfully!"
```
