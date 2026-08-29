# 💿 Lab 13: Custom VM Images & Storage Export

## 🎯 Objective
Master Compute Engine golden image management:
1. Provision and customize a source VM.
2. Stop the VM and create a **Custom Disk Image** with family tags.
3. Launch a new instance directly from your Custom Image.
4. Export the custom image as a compressed `tar.gz` to **Cloud Storage**.

---

## 🛠️ Step 1: Set Variables & Setup

```bash
export PROJECT_ID=$(gcloud config get-value project)
export ZONE="us-central1-a"
export SOURCE_VM="golden-base-vm"
export CUSTOM_IMAGE="debian-custom-v1"
export IMAGE_FAMILY="custom-debian"
export TARGET_VM="golden-clone-vm"
export EXPORT_BUCKET="vm-images-${PROJECT_ID}-$RANDOM"
```

---

## 🚀 Step 2: Build Golden Base VM & Custom Image

### 1. Create Base VM
```bash
gcloud compute instances create "$SOURCE_VM" \
    --zone="$ZONE" \
    --machine-type="e2-micro" \
    --provisioning-model="SPOT" \
    --image-family="debian-12" \
    --image-project="debian-cloud"
```

### 2. Stop Base VM
```bash
gcloud compute instances stop "$SOURCE_VM" --zone="$ZONE"
```

### 3. Create Custom Image from Boot Disk
```bash
gcloud compute images create "$CUSTOM_IMAGE" \
    --source-disk="$SOURCE_VM" \
    --source-disk-zone="$ZONE" \
    --family="$IMAGE_FAMILY" \
    --description="Golden master image with custom configs"
```

---

## ⚡ Step 3: Launch New VM from Custom Image

```bash
gcloud compute instances create "$TARGET_VM" \
    --zone="$ZONE" \
    --image-family="$IMAGE_FAMILY" \
    --machine-type="e2-micro" \
    --provisioning-model="SPOT"
```

---

## 📦 Step 4: Export Custom Image to Cloud Storage

```bash
# 1. Create export bucket
gcloud storage buckets create "gs://${EXPORT_BUCKET}" --location="us-central1"

# 2. Export image to GCS
gcloud compute images export \
    --image="$CUSTOM_IMAGE" \
    --destination-uri="gs://${EXPORT_BUCKET}/debian-v1.tar.gz" \
    --export-format="vmdk"
```

---

## 🔍 Verification Checklist

```bash
# 1. List custom images in your project
gcloud compute images list --no-standard-images

# 2. List exported image file in GCS
gcloud storage ls "gs://${EXPORT_BUCKET}/"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete instances
gcloud compute instances delete "$SOURCE_VM" "$TARGET_VM" --zone="$ZONE" --delete-disks=all --quiet

# 2. Delete Custom Image
gcloud compute images delete "$CUSTOM_IMAGE" --quiet

# 3. Delete Export Bucket
gcloud storage rm --recursive "gs://${EXPORT_BUCKET}"

echo "✅ Lab 13 Teardown Completed Successfully!"
```
