# 🌐 Lab 12: External HTTP Application Load Balancer

## 🎯 Objective
Understand GCP's Global / Regional External HTTP(S) Load Balancing architecture:
1. Create a lightweight backend VM with an unmanaged instance group.
2. Configure **HTTP Health Checks** and a **Backend Service**.
3. Create a **URL Map** (routing table) and **Target HTTP Proxy**.
4. Reserve an external IP and deploy a **Global Forwarding Rule**.
5. Test high-availability load balancing from Termux.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export ZONE="us-central1-a"
export VM_NAME="lb-backend-vm"
export GROUP_NAME="lb-unmanaged-group"
export HEALTH_CHECK="lb-http-health"
export BACKEND_SERVICE="web-backend-service"
export URL_MAP="web-url-map"
export HTTP_PROXY="web-http-proxy"
export FORWARDING_RULE="web-forwarding-rule"

gcloud services enable compute.googleapis.com
```

---

## 🚀 Step 2: Create Backend VM & Unmanaged Instance Group

### 1. Create Backend VM
```bash
gcloud compute instances create "$VM_NAME" \
    --zone="$ZONE" \
    --machine-type="e2-micro" \
    --provisioning-model="SPOT" \
    --metadata=startup-script='#! /bin/bash
apt-get update && apt-get install -y nginx
echo "Serving via Global GCP Load Balancer! $(hostname)" > /var/www/html/index.html'
```

### 2. Create Unmanaged Instance Group & Add VM
```bash
gcloud compute instance-groups unmanaged create "$GROUP_NAME" --zone="$ZONE"

gcloud compute instance-groups unmanaged add-instances "$GROUP_NAME" \
    --zone="$ZONE" \
    --instances="$VM_NAME"

gcloud compute instance-groups unmanaged set-named-ports "$GROUP_NAME" \
    --zone="$ZONE" \
    --named-ports="http:80"
```

---

## 🏗️ Step 3: Build Load Balancer Pipeline

### 1. Create Health Check & Backend Service
```bash
gcloud compute health-checks create http "$HEALTH_CHECK" --port=80

gcloud compute backend-services create "$BACKEND_SERVICE" \
    --protocol=HTTP \
    --health-checks="$HEALTH_CHECK" \
    --global

gcloud compute backend-services add-backend "$BACKEND_SERVICE" \
    --instance-group="$GROUP_NAME" \
    --instance-group-zone="$ZONE" \
    --global
```

### 2. Create URL Map, Target HTTP Proxy & Global Forwarding Rule
```bash
# Create URL Map routing all traffic to backend service
gcloud compute url-maps create "$URL_MAP" \
    --default-service="$BACKEND_SERVICE"

# Create Target HTTP Proxy
gcloud compute target-http-proxies create "$HTTP_PROXY" \
    --url-map="$URL_MAP"

# Create Global Forwarding Rule (Allocates public VIP)
gcloud compute forwarding-rules create "$FORWARDING_RULE" \
    --global \
    --target-http-proxy="$HTTP_PROXY" \
    --ports=80
```

---

## 🔍 Step 4: Verification & Testing

```bash
# 1. Get Load Balancer IP Address
export LB_IP=$(gcloud compute forwarding-rules describe "$FORWARDING_RULE" --global --format="value(IPAddress)")
echo "Load Balancer Public IP: http://${LB_IP}"

# 2. Wait ~2-3 minutes for global propagation, then test
curl -m 10 "http://${LB_IP}"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!WARNING]
> Global Forwarding Rules and Load Balancers incur hourly management fees. Clean them up immediately after testing:

```bash
# 1. Delete Forwarding Rule
gcloud compute forwarding-rules delete "$FORWARDING_RULE" --global --quiet

# 2. Delete Target HTTP Proxy
gcloud compute target-http-proxies delete "$HTTP_PROXY" --quiet

# 3. Delete URL Map
gcloud compute url-maps delete "$URL_MAP" --quiet

# 4. Delete Backend Service
gcloud compute backend-services delete "$BACKEND_SERVICE" --global --quiet

# 5. Delete Health Check
gcloud compute health-checks delete "$HEALTH_CHECK" --quiet

# 6. Delete Instance Group & Backend VM
gcloud compute instance-groups unmanaged delete "$GROUP_NAME" --zone="$ZONE" --quiet
gcloud compute instances delete "$VM_NAME" --zone="$ZONE" --delete-disks=all --quiet

echo "✅ Lab 12 Teardown Completed Successfully!"
```
