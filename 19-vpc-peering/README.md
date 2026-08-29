# 🔗 Lab 19: VPC Network Peering

## 🎯 Objective
Master private inter-network connectivity with VPC Network Peering:
1. Create two independent custom VPC networks (`vpc-alpha` and `vpc-beta`) with non-overlapping IP spaces.
2. Establish bi-directional VPC Peering between both networks.
3. Configure custom route exports and imports.
4. Verify peering state (`ACTIVE`) and cleanly remove peerings and networks.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export VPC_A="vpc-alpha"
export SUBNET_A="subnet-alpha"
export VPC_B="vpc-beta"
export SUBNET_B="subnet-beta"

gcloud services enable compute.googleapis.com
```

---

## 🚀 Step 2: Create Custom VPCs & Subnets

### 1. Create VPC Alpha (10.1.0.0/16)
```bash
gcloud compute networks create "$VPC_A" --subnet-mode=custom

gcloud compute networks subnets create "$SUBNET_A" \
    --network="$VPC_A" \
    --region="$REGION" \
    --range="10.1.0.0/24"
```

### 2. Create VPC Beta (10.2.0.0/16)
```bash
gcloud compute networks create "$VPC_B" --subnet-mode=custom

gcloud compute networks subnets create "$SUBNET_B" \
    --network="$VPC_B" \
    --region="$REGION" \
    --range="10.2.0.0/24"
```

---

## 🔗 Step 3: Establish Bi-Directional VPC Peering

### 1. Create Peering from Alpha to Beta
```bash
gcloud compute networks peerings create peer-alpha-to-beta \
    --network="$VPC_A" \
    --peer-network="$VPC_B" \
    --auto-create-routes
```

### 2. Create Peering from Beta to Alpha
```bash
gcloud compute networks peerings create peer-beta-to-alpha \
    --network="$VPC_B" \
    --peer-network="$VPC_A" \
    --auto-create-routes
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. List peerings and verify status is ACTIVE
gcloud compute networks peerings list --network="$VPC_A"
gcloud compute networks peerings list --network="$VPC_B"

# 2. View dynamic peering routes
gcloud compute routes list --filter="network:$VPC_A"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Peerings
gcloud compute networks peerings delete peer-alpha-to-beta --network="$VPC_A" --quiet
gcloud compute networks peerings delete peer-beta-to-alpha --network="$VPC_B" --quiet

# 2. Delete Subnets
gcloud compute networks subnets delete "$SUBNET_A" --region="$REGION" --quiet
gcloud compute networks subnets delete "$SUBNET_B" --region="$REGION" --quiet

# 3. Delete VPC Networks
gcloud compute networks delete "$VPC_A" "$VPC_B" --quiet

echo "✅ Lab 19 Teardown Completed Successfully!"
```
