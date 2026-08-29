# 🚇 Lab 42: Identity-Aware Proxy (IAP TCP Forwarding Tunnel)

## 🎯 Objective
Achieve zero-trust administrative access without external public IP addresses or jump boxes:
1. Provision a private VM without an external public IP.
2. Create the requisite **IAP TCP Forwarding Firewall Rule** (`35.235.240.0/20`).
3. Connect via an encrypted IAP tunnel directly to TCP port 22 / custom ports.
4. Clean up private VM and firewall rule.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export ZONE="us-central1-a"
export VM_NAME="private-bastion-vm"
export FW_RULE="allow-iap-ssh-ingress"

gcloud services enable \
    iap.googleapis.com \
    compute.googleapis.com
```

---

## 🚀 Step 2: Configure Firewall & Private VM

### 1. Create Firewall Rule for Google IAP VIP (`35.235.240.0/20`)
```bash
gcloud compute firewall-rules create "$FW_RULE" \
    --network=default \
    --action=ALLOW \
    --direction=INGRESS \
    --rules=tcp:22 \
    --source-ranges=35.235.240.0/20 \
    --description="Allow Google IAP TCP tunneling for SSH"
```

### 2. Create VM without External IP (Private Only)
```bash
gcloud compute instances create "$VM_NAME" \
    --zone="$ZONE" \
    --machine-type="e2-micro" \
    --provisioning-model="SPOT" \
    --no-address
```

---

## 🚇 Step 3: Tunnel & Connect via IAP

### 1. Test IAP TCP Tunnel Mapping (Local port 2222 -> VM port 22)
```bash
# Verify IAP tunnel creation ability in background
gcloud compute start-iap-tunnel "$VM_NAME" 22 \
    --local-host-port=localhost:2222 \
    --zone="$ZONE" &
TUNNEL_PID=$!

sleep 5
kill $TUNNEL_PID 2>/dev/null || true
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Private VM
gcloud compute instances delete "$VM_NAME" --zone="$ZONE" --delete-disks=all --quiet

# 2. Delete IAP Firewall Rule
gcloud compute firewall-rules delete "$FW_RULE" --quiet

echo "✅ Lab 42 Teardown Completed Successfully!"
```
