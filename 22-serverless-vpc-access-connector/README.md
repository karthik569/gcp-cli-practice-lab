# 🔌 Lab 22: Serverless VPC Access Connector

## 🎯 Objective
Enable Serverless services (Cloud Run, Cloud Functions, App Engine) to securely talk to internal VPC resources (Cloud SQL, internal VMs):
1. Reserve an internal IP range (`/28`) for the connector.
2. Provision a **Serverless VPC Access Connector** via `gcloud vpc-access`.
3. Configure Cloud Run to route private egress through the connector.
4. Clean up connector to avoid idle instance charges.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export CONNECTOR_NAME="serverless-vpc-conn"
export IP_RANGE="10.8.0.0/28"

# Enable VPC Access API
gcloud services enable vpcaccess.googleapis.com
```

---

## 🚀 Step 2: Create Serverless VPC Connector

```bash
gcloud vpc-access connectors create "$CONNECTOR_NAME" \
    --region="$REGION" \
    --network="default" \
    --range="$IP_RANGE" \
    --min-instances=2 \
    --max-instances=3 \
    --machine-type="e2-micro"
```

---

## ⚡ Step 3: Deploy Cloud Run Service using VPC Connector

Deploy a Cloud Run microservice configured to route all private RFC1918 traffic through the connector:

```bash
gcloud run deploy private-bridge-service \
    --image="us-docker.pkg.dev/cloudrun/container/hello:latest" \
    --region="$REGION" \
    --vpc-connector="$CONNECTOR_NAME" \
    --vpc-egress="private-ranges-only" \
    --allow-unauthenticated \
    --memory="128Mi"
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. Describe connector status (should be READY)
gcloud vpc-access connectors describe "$CONNECTOR_NAME" --region="$REGION"

# 2. List connectors
gcloud vpc-access connectors list --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!IMPORTANT]
> VPC Connectors run minimal underlying VM instances. Delete when not in use:

```bash
# 1. Delete Cloud Run Service
gcloud run services delete private-bridge-service --region="$REGION" --quiet

# 2. Delete VPC Access Connector
gcloud vpc-access connectors delete "$CONNECTOR_NAME" --region="$REGION" --quiet

echo "✅ Lab 22 Teardown Completed Successfully!"
```
