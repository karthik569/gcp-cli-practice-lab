# 🚀 Lab 43: Cloud Deploy (Serverless Delivery Pipelines)

## 🎯 Objective
Master continuous delivery and release automation with Google Cloud Deploy:
1. Define a multi-stage **Cloud Deploy Pipeline** in YAML.
2. Define deployment **Targets** (e.g. Cloud Run dev & prod).
3. Apply and register the pipeline with `gcloud deploy apply`.
4. Inspect release progression and rollouts.
5. Decommission delivery pipeline.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export PIPELINE_NAME="app-delivery-pipeline"

gcloud services enable \
    clouddeploy.googleapis.com \
    run.googleapis.com
```

---

## 📜 Step 2: Define Delivery Pipeline & Target

```bash
cat << 'EOF' > clouddeploy.yaml
apiVersion: deploy.cloud.google.com/v1
kind: DeliveryPipeline
metadata:
  name: app-delivery-pipeline
description: "Application promotion pipeline"
serialPipeline:
  stages:
  - targetId: run-dev-target
---
apiVersion: deploy.cloud.google.com/v1
kind: Target
metadata:
  name: run-dev-target
description: "Dev Cloud Run target"
run:
  location: projects/PROJECT_ID_PLACEHOLDER/locations/us-central1
EOF

# Substitute Project ID
sed -i "s/PROJECT_ID_PLACEHOLDER/${PROJECT_ID}/g" clouddeploy.yaml
```

---

## 🚀 Step 3: Apply Pipeline Configuration

```bash
# Apply pipeline definition to Cloud Deploy
gcloud deploy apply \
    --file=clouddeploy.yaml \
    --region="$REGION"

rm -f clouddeploy.yaml
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. List delivery pipelines
gcloud deploy delivery-pipelines list --region="$REGION"

# 2. List targets
gcloud deploy targets list --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Target
gcloud deploy targets delete run-dev-target --region="$REGION" --quiet

# 2. Delete Delivery Pipeline
gcloud deploy delivery-pipelines delete "$PIPELINE_NAME" --region="$REGION" --quiet

echo "✅ Lab 43 Teardown Completed Successfully!"
```
