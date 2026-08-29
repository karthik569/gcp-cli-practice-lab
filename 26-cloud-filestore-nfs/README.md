# 📁 Lab 26: Cloud Filestore (Managed NFS File Storage)

## 🎯 Objective
Master managed Network File System (NFS) storage in Google Cloud:
1. Understand Cloud Filestore tiers (Basic HDD / Enterprise).
2. Provision a **Filestore Instance** via `gcloud filestore`.
3. Retrieve the NFS mount point and export path.
4. Clean up the Filestore instance immediately to prevent storage costs.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export ZONE="us-central1-a"
export FILESTORE_NAME="lab-nfs-store"
export SHARE_NAME="shared_data"

gcloud services enable file.googleapis.com
```

---

## 🚀 Step 2: Provision Filestore Instance

> [!NOTE]
> Filestore Basic HDD has a minimum 1TB capacity. We will create it to inspect the CLI configuration, and tear down immediately.

```bash
gcloud filestore instances create "$FILESTORE_NAME" \
    --zone="$ZONE" \
    --tier="BASIC_HDD" \
    --file-share="name=${SHARE_NAME},capacity=1TB" \
    --network="name=default"
```

---

## 🔍 Step 3: Verification Checklist

```bash
# 1. Describe Filestore instance state & IP endpoint
gcloud filestore instances describe "$FILESTORE_NAME" --zone="$ZONE" --format="json(name,state,networks.ipAddresses,fileShares)"

# 2. List all Filestore instances
gcloud filestore instances list --zone="$ZONE"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!CAUTION]
> Filestore instances incur hourly charges for provisioned storage. Delete immediately after testing:

```bash
gcloud filestore instances delete "$FILESTORE_NAME" --zone="$ZONE" --quiet

echo "✅ Lab 26 Teardown Completed Successfully!"
```
