# 🌐 Lab 08: VPC Networking & Cloud NAT

## 🎯 Objective
Master Google Cloud Virtual Private Cloud (VPC) enterprise networking:
1. Create a custom-mode **VPC Network** with dedicated subnets.
2. Enable **Private Google Access** on subnets.
3. Reserve a regional **Static External IP Address**.
4. Configure a **Cloud Router** and **Cloud NAT Gateway** (allowing private VMs to access the internet securely without public IPs).
5. Build custom ingress and egress firewall rules.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export VPC_NAME="enterprise-vpc"
export SUBNET_NAME="app-subnet-us-central1"
export ROUTER_NAME="nat-router"
export NAT_NAME="app-nat-gw"
export IP_NAME="nat-static-ip"
export FW_INTERNAL="allow-internal-traffic"

# Enable Compute API
gcloud services enable compute.googleapis.com
```

---

## 🚀 Step 2: Create Custom VPC & Subnet

### 1. Create Custom VPC (Without default auto-generated subnets)
```bash
gcloud compute networks create "$VPC_NAME" \
    --subnet-mode=custom \
    --bgp-routing-mode=regional
```

### 2. Create Subnet with Private Google Access
```bash
gcloud compute networks subnets create "$SUBNET_NAME" \
    --network="$VPC_NAME" \
    --region="$REGION" \
    --range="10.10.1.0/24" \
    --enable-private-ip-google-access
```

### 3. Create Internal Communication Firewall Rule
```bash
gcloud compute firewall-rules create "$FW_INTERNAL" \
    --network="$VPC_NAME" \
    --action=ALLOW \
    --direction=INGRESS \
    --rules=all \
    --source-ranges="10.10.0.0/16"
```

---

## 🛡️ Step 3: Configure Cloud NAT & Cloud Router

### 1. Reserve Static External IP Address for NAT
```bash
gcloud compute addresses create "$IP_NAME" --region="$REGION"
```

### 2. Create Cloud Router
```bash
gcloud compute routers create "$ROUTER_NAME" \
    --network="$VPC_NAME" \
    --region="$REGION"
```

### 3. Create Cloud NAT Gateway
```bash
gcloud compute routers nats create "$NAT_NAME" \
    --router="$ROUTER_NAME" \
    --region="$REGION" \
    --nat-custom-subnet-ip-ranges="$SUBNET_NAME" \
    --nat-external-ip-pool="$IP_NAME" \
    --enable-logging
```

---

## 🔍 Verification Checklist

```bash
# 1. Describe VPC network
gcloud compute networks describe "$VPC_NAME"

# 2. List subnets in custom VPC
gcloud compute networks subnets list --network="$VPC_NAME"

# 3. Check Cloud NAT configuration
gcloud compute routers nats describe "$NAT_NAME" \
    --router="$ROUTER_NAME" \
    --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!WARNING]
> Cloud NAT and Static External IP addresses incur hourly reservation fees. Delete in the exact order below:

```bash
# 1. Delete Cloud NAT Gateway
gcloud compute routers nats delete "$NAT_NAME" \
    --router="$ROUTER_NAME" \
    --region="$REGION" \
    --quiet

# 2. Delete Cloud Router
gcloud compute routers delete "$ROUTER_NAME" --region="$REGION" --quiet

# 3. Release Reserved Static IP Address
gcloud compute addresses delete "$IP_NAME" --region="$REGION" --quiet

# 4. Delete Firewall Rules
gcloud compute firewall-rules delete "$FW_INTERNAL" --quiet

# 5. Delete Subnet
gcloud compute networks subnets delete "$SUBNET_NAME" --region="$REGION" --quiet

# 6. Delete VPC Network
gcloud compute networks delete "$VPC_NAME" --quiet

echo "✅ Lab 08 Teardown Completed Successfully!"
```
