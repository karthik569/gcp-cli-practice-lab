# ☸️ Lab 09: Google Kubernetes Engine (GKE)

## 🎯 Objective
Master GKE cluster lifecycle and workload operations:
1. Provision a cost-optimized, single-zone **GKE Standard Cluster** using Spot VMs.
2. Configure local Termux `kubectl` authentication credentials.
3. Deploy a sample microservice workload and service.
4. Scale node pools and inspect cluster health.
5. Perform an immediate, clean cluster teardown to prevent cluster management fees.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export ZONE="us-central1-a"
export CLUSTER_NAME="lab-k8s-cluster"

# Enable GKE API
gcloud services enable container.googleapis.com
```

---

## 🚀 Step 2: Provision Cost-Optimized GKE Cluster

Create a minimal 1-node Spot cluster with small machine type to minimize costs while practicing:

```bash
gcloud container clusters create "$CLUSTER_NAME" \
    --zone="$ZONE" \
    --num-nodes=1 \
    --machine-type="e2-medium" \
    --spot \
    --disk-size="20" \
    --disk-type="pd-standard" \
    --enable-ip-alias \
    --no-enable-master-authorized-networks
```

---

## 🔑 Step 3: Fetch Credentials & Deploy Workload

### 1. Fetch Cluster Credentials to local Kubeconfig
```bash
gcloud container clusters get-credentials "$CLUSTER_NAME" --zone="$ZONE"
```

### 2. Deploy Sample Nginx Application
```bash
# If kubectl is installed in Termux:
kubectl create deployment web-app --image=nginx:alpine --replicas=2
kubectl expose deployment web-app --type=ClusterIP --port=80
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. Check cluster status
gcloud container clusters describe "$CLUSTER_NAME" --zone="$ZONE" --format="value(status)"

# 2. List node pools
gcloud container node-pools list --cluster="$CLUSTER_NAME" --zone="$ZONE"

# 3. View Kubernetes pods and services
kubectl get pods,services
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!CAUTION]
> GKE clusters incur hourly management fees ($0.10/hour) plus underlying VM and storage costs. Always delete the cluster immediately after completing your practice session.

```bash
# Delete GKE cluster (and all associated node VMs, disks, and forwarding rules)
gcloud container clusters delete "$CLUSTER_NAME" \
    --zone="$ZONE" \
    --quiet

echo "✅ Lab 09 Teardown Completed Successfully!"
```
