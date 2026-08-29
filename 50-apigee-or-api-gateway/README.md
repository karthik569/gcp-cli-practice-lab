# 🚪 Lab 50: Google Cloud API Gateway

## 🎯 Objective
Publish, secure, and monitor APIs using fully-managed Google Cloud API Gateway:
1. Define a standard **OpenAPI 2.0 (Swagger)** specification.
2. Create an **API** entity and deploy an **API Config** in `gcloud api-gateway`.
3. Provision an **API Gateway** endpoint.
4. Test endpoint invocation and deprovision resources.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export API_ID="microservices-api"
export CONFIG_ID="v1-config"
export GATEWAY_ID="main-api-gateway"

gcloud services enable \
    apigateway.googleapis.com \
    servicemanagement.googleapis.com \
    servicecontrol.googleapis.com
```

---

## 📜 Step 2: Define OpenAPI 2.0 Specification

```bash
cat << 'EOF' > openapi2.yaml
swagger: "2.0"
info:
  title: "Termux Practice API"
  description: "API Gateway proxy test"
  version: "1.0.0"
schemes:
  - "https"
produces:
  - "application/json"
paths:
  /hello:
    get:
      summary: "Sample Hello World"
      operationId: "getHello"
      x-google-backend:
        address: "https://httpbin.org/get"
      responses:
        '200':
          description: "Success response"
EOF
```

---

## 🚀 Step 3: Create API, Config & Deploy Gateway

### 1. Create API
```bash
gcloud api-gateway apis create "$API_ID" --project="$PROJECT_ID"
```

### 2. Create API Config
```bash
gcloud api-gateway api-configs create "$CONFIG_ID" \
    --api="$API_ID" \
    --openapi-spec=openapi2.yaml \
    --project="$PROJECT_ID"

rm -f openapi2.yaml
```

### 3. Deploy API Gateway
```bash
gcloud api-gateway gateways create "$GATEWAY_ID" \
    --api="$API_ID" \
    --api-config="$CONFIG_ID" \
    --location="$REGION" \
    --project="$PROJECT_ID"
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. Get Gateway Host URL
export GW_HOST=$(gcloud api-gateway gateways describe "$GATEWAY_ID" --location="$REGION" --format="value(defaultHostname)")
echo "Gateway Host URL: https://${GW_HOST}/hello"

# 2. Test endpoint
curl -s "https://${GW_HOST}/hello"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Gateway
gcloud api-gateway gateways delete "$GATEWAY_ID" --location="$REGION" --quiet

# 2. Delete API Config
gcloud api-gateway api-configs delete "$CONFIG_ID" --api="$API_ID" --quiet

# 3. Delete API
gcloud api-gateway apis delete "$API_ID" --quiet

echo "✅ Lab 50 Teardown Completed Successfully!"
```
