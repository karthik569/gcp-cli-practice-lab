# 🎯 Lab 36: Vertex AI Model Registry & Endpoints

## 🎯 Objective
Master machine learning model deployment lifecycle on Google Cloud:
1. Create a **Vertex AI Endpoint** for real-time model serving.
2. Inspect Model Registry metadata and deployed endpoint specifications.
3. Manage traffic split rules across deployed models.
4. Clean up Vertex AI Endpoints to avoid dedicated compute charges.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export ENDPOINT_NAME="fraud-detection-endpoint"

gcloud services enable aiplatform.googleapis.com
```

---

## 🚀 Step 2: Create Vertex AI Endpoint

```bash
gcloud ai endpoints create \
    --region="$REGION" \
    --display-name="$ENDPOINT_NAME"
```

---

## 🔍 Step 3: Verification Checklist

```bash
# 1. List Vertex AI endpoints
gcloud ai endpoints list --region="$REGION"

# 2. Get Endpoint ID
export ENDPOINT_ID=$(gcloud ai endpoints list --region="$REGION" --filter="displayName:$ENDPOINT_NAME" --format="value(name)")

# 3. Describe endpoint configuration
gcloud ai endpoints describe "$ENDPOINT_ID" --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete Vertex AI Endpoint
gcloud ai endpoints delete "$ENDPOINT_ID" --region="$REGION" --quiet

echo "✅ Lab 36 Teardown Completed Successfully!"
```
