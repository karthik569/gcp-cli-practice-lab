# 🖥️ Lab 03: Compute Engine (VM Lifecycle & Automation)

## 🎯 Objective
Learn production Compute Engine (GCE) operations:
1. Provision cost-optimized **Spot / Preemptible VMs** with minimal resource footprints (`e2-micro`).
2. Automate server bootstrap using **Metadata Startup Scripts**.
3. Create custom **VPC Firewall Rules** matching network tags.
4. Manage instance lifecycle (Stop, Start, Resize machine types).
5. Create and restore **Persistent Disk Snapshots**.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export ZONE="us-central1-a"
export VM_NAME="web-lab-instance"
export FW_RULE="allow-http-web-lab"
export SNAPSHOT_NAME="web-disk-snapshot"

# Enable Compute Engine API
gcloud services enable compute.googleapis.com
```

---

## 🚀 Step 2: Create Custom Firewall Rule

Create a targeted firewall rule opening TCP port 80 only for instances tagged with `http-server`:

```bash
gcloud compute firewall-rules create "$FW_RULE" \
    --direction=INGRESS \
    --priority=1000 \
    --network=default \
    --action=ALLOW \
    --rules=tcp:80 \
    --source-ranges=0.0.0.0/0 \
    --target-tags=http-server \
    --description="Allow HTTP traffic for web lab"
```

---

## ⚡ Step 3: Provision Spot VM with Startup Script

Create an `e2-micro` Spot VM with a startup script that automatically installs Nginx and creates a custom index page:

```bash
# Create startup script locally
cat << 'EOF' > startup.sh
#! /bin/bash
apt-get update
apt-get install -y nginx
echo "<h1>🚀 Deployed from Termux via gcloud CLI! Host: $(hostname)</h1>" > /var/www/html/index.html
systemctl restart nginx
EOF

# Launch Spot VM
gcloud compute instances create "$VM_NAME" \
    --zone="$ZONE" \
    --machine-type="e2-micro" \
    --provisioning-model="SPOT" \
    --instance-termination-action="DELETE" \
    --tags="http-server" \
    --metadata-from-file="startup-script=startup.sh" \
    --image-family="debian-12" \
    --image-project="debian-cloud" \
    --boot-disk-size="10GB" \
    --boot-disk-type="pd-standard"

rm -f startup.sh
```

---

## 🔍 Step 4: Verification & Web Testing

### 1. Check VM Status & IP Address
```bash
# Get external IP
export EXTERNAL_IP=$(gcloud compute instances describe "$VM_NAME" \
    --zone="$ZONE" \
    --format="value(networkInterfaces[0].accessConfigs[0].natIP)")

echo "Instance External IP: http://${EXTERNAL_IP}"

# Test web server response from Termux
curl -m 5 "http://${EXTERNAL_IP}"
```

### 2. View Serial Port & Startup Logs
```bash
gcloud compute instances get-serial-port-output "$VM_NAME" --zone="$ZONE" | tail -n 30
```

---

## 💾 Step 5: Disk Snapshot & Lifecycle Ops

### 1. Create a Snapshot of the Boot Disk
```bash
gcloud compute disks snapshot "${VM_NAME}" \
    --zone="$ZONE" \
    --snapshot-names="$SNAPSHOT_NAME" \
    --description="Backup of web lab boot disk"

# List snapshots
gcloud compute snapshots list
```

### 2. Stop and Start the Instance
```bash
# Stop VM (avoids compute charges while disk is preserved)
gcloud compute instances stop "$VM_NAME" --zone="$ZONE"

# Start VM
gcloud compute instances start "$VM_NAME" --zone="$ZONE"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!IMPORTANT]
> Running VMs and Disks incur continuous charges. Always delete them when done practicing.

```bash
# 1. Delete VM instance (and its attached boot disk)
gcloud compute instances delete "$VM_NAME" \
    --zone="$ZONE" \
    --delete-disks=all \
    --quiet

# 2. Delete Disk Snapshot
gcloud compute snapshots delete "$SNAPSHOT_NAME" --quiet

# 3. Delete Firewall Rule
gcloud compute firewall-rules delete "$FW_RULE" --quiet

echo "✅ Lab 03 Teardown Completed Successfully!"
```
