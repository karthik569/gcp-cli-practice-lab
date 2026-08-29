# 🧹 Lab 46: Artifact Registry Automated Cleanup Policies

## 🎯 Objective
Prevent container storage bloat and optimize registry storage costs:
1. Create an Artifact Registry repository.
2. Define a **Cleanup Policy** (delete untagged images older than 7 days, retain last 5 tagged releases).
3. Apply cleanup policies with `gcloud artifacts repositories set-cleanup-policies`.
4. Clean up registry repository.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export REPO_NAME="microservices-clean"

gcloud services enable artifactregistry.googleapis.com
```

---

## 🚀 Step 2: Create Repository & Define Cleanup Policy

### 1. Create Repository
```bash
gcloud artifacts repositories create "$REPO_NAME" \
    --repository-format=docker \
    --location="$REGION"
```

### 2. Define Cleanup Policy JSON
```bash
cat << 'EOF' > cleanup-policy.json
[
  {
    "name": "delete-untagged-old",
    "action": {"type": "Delete"},
    "condition": {
      "tagState": "UNTAGGED",
      "olderThan": "7d"
    }
  },
  {
    "name": "keep-last-5-releases",
    "action": {"type": "Keep"},
    "mostRecentVersions": {
      "keepCount": 5
    }
  }
]
EOF
```

### 3. Apply Cleanup Policy
```bash
gcloud artifacts repositories set-cleanup-policies "$REPO_NAME" \
    --location="$REGION" \
    --policy=cleanup-policy.json

rm -f cleanup-policy.json
```

---

## 🔍 Step 3: Verification Checklist

```bash
# Describe repository cleanup policies
gcloud artifacts repositories get-cleanup-policies "$REPO_NAME" --location="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete repository
gcloud artifacts repositories delete "$REPO_NAME" --location="$REGION" --quiet

echo "✅ Lab 46 Teardown Completed Successfully!"
```
