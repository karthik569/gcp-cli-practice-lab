# ⚡ Lab 04: Serverless (Cloud Run & Cloud Functions 2nd Gen)

## 🎯 Objective
Master modern serverless deployment and traffic management:
1. Deploy containerized microservices to **Cloud Run** with custom concurrency and memory.
2. Perform **Canary Deployments** with percentage-based traffic splitting.
3. Manage Cloud Run Revisions, tags, and environment variables.
4. Deploy an HTTP-triggered **Cloud Function (2nd Gen)** from source.
5. Invoke authenticated and unauthenticated endpoints.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export RUN_SERVICE="order-service"
export FUNCTION_NAME="payment-webhook"

# Enable required APIs
gcloud services enable \
    run.googleapis.com \
    cloudfunctions.googleapis.com \
    cloudbuild.googleapis.com \
    artifactregistry.googleapis.com
```

---

## 🚀 Step 2: Deploy Cloud Run Service (Revision 1)

Deploy a sample container with minimal resources (128MiB memory, 1 vCPU, scale-to-zero):

```bash
gcloud run deploy "$RUN_SERVICE" \
    --image="us-docker.pkg.dev/cloudrun/container/hello:latest" \
    --region="$REGION" \
    --platform="managed" \
    --allow-unauthenticated \
    --memory="128Mi" \
    --min-instances=0 \
    --max-instances=2 \
    --set-env-vars="VERSION=1.0.0,ENV=dev" \
    --tag="v1"
```

---

## 🔄 Step 3: Deploy Revision 2 & Practice Traffic Splitting

### 1. Deploy Revision 2 (without shifting 100% traffic immediately)
```bash
gcloud run deploy "$RUN_SERVICE" \
    --image="us-docker.pkg.dev/cloudrun/container/hello:latest" \
    --region="$REGION" \
    --platform="managed" \
    --no-traffic \
    --tag="v2" \
    --set-env-vars="VERSION=2.0.0,ENV=canary"
```

### 2. Split Traffic (80% to v1, 20% to v2 - Canary Release)
```bash
gcloud run services update-traffic "$RUN_SERVICE" \
    --region="$REGION" \
    --to-tags="v1=80,v2=20"
```

### 3. Promote v2 to 100% Traffic
```bash
gcloud run services update-traffic "$RUN_SERVICE" \
    --region="$REGION" \
    --to-latest
```

---

## ⚡ Step 4: Deploy Cloud Function (2nd Gen) from Inline Source

### 1. Create Function Code
```bash
mkdir -p /tmp/gcp_fn_src && cd /tmp/gcp_fn_src

cat << 'EOF' > main.py
import functions_framework
from flask import jsonify

@functions_framework.http
def handle_payment(request):
    request_json = request.get_json(silent=True)
    return jsonify({
        "status": "PROCESSED",
        "message": "Payment webhook received successfully",
        "source": "Termux gcloud CLI"
    }), 200
EOF

cat << 'EOF' > requirements.txt
functions-framework==3.*
flask==3.*
EOF
```

### 2. Deploy 2nd Gen Function
```bash
gcloud functions deploy "$FUNCTION_NAME" \
    --gen2 \
    --runtime="python311" \
    --region="$REGION" \
    --source="/tmp/gcp_fn_src" \
    --entry-point="handle_payment" \
    --trigger-http \
    --allow-unauthenticated \
    --memory="128Mi"
```

---

## 🔍 Step 5: Verification & Testing

```bash
# 1. Test Cloud Run Service URL
export RUN_URL=$(gcloud run services describe "$RUN_SERVICE" --region="$REGION" --format="value(status.url)")
echo "Cloud Run URL: $RUN_URL"
curl -s "$RUN_URL"

# 2. Test Cloud Function URL
export FN_URL=$(gcloud functions describe "$FUNCTION_NAME" --region="$REGION" --gen2 --format="value(serviceConfig.uri)")
echo "Cloud Function URL: $FN_URL"
curl -s -X POST "$FN_URL" -H "Content-Type: application/json" -d '{"amount": 99.99}'
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Cloud Run Service
gcloud run services delete "$RUN_SERVICE" --region="$REGION" --quiet

# 2. Delete Cloud Function
gcloud functions delete "$FUNCTION_NAME" --region="$REGION" --gen2 --quiet

# 3. Clean up local files
rm -rf /tmp/gcp_fn_src

echo "✅ Lab 04 Teardown Completed Successfully!"
```
