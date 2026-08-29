# ⚡ Lab 18: Eventarc (Event-Driven Cloud Run Triggers)

## 🎯 Objective
Master event routing with Google Eventarc:
1. Deploy a receiver **Cloud Run** service.
2. Create an **Eventarc Trigger** listening for Cloud Storage object creation (`google.cloud.storage.object.v1.finalized`).
3. Upload an object to GCS and verify automated asynchronous execution.
4. Clean up all event-driven resources.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export BUCKET_NAME="eventarc-source-${PROJECT_ID}-$RANDOM"
export TRIGGER_NAME="gcs-object-trigger"
export RUN_RECEIVER="event-logger-service"

# Enable Eventarc & Eventing APIs
gcloud services enable \
    eventarc.googleapis.com \
    run.googleapis.com \
    storage.googleapis.com \
    logging.googleapis.com
```

---

## 🚀 Step 2: Deploy Cloud Run Receiver & Create GCS Bucket

### 1. Deploy Cloud Run Receiver
```bash
gcloud run deploy "$RUN_RECEIVER" \
    --image="us-docker.pkg.dev/cloudrun/container/hello:latest" \
    --region="$REGION" \
    --allow-unauthenticated \
    --memory="128Mi"
```

### 2. Create Storage Bucket
```bash
gcloud storage buckets create "gs://${BUCKET_NAME}" --location="$REGION"
```

---

## 🔗 Step 3: Create Eventarc Trigger

```bash
# Grant Cloud Storage service agent pubsub publisher role
export GCS_SA=$(gcloud storage service-agent)
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member="serviceAccount:${GCS_SA}" \
    --role="roles/pubsub.publisher"

# Create Eventarc trigger for GCS object finalization
gcloud eventarc triggers create "$TRIGGER_NAME" \
    --location="$REGION" \
    --destination-run-service="$RUN_RECEIVER" \
    --destination-run-region="$REGION" \
    --event-filters="type=google.cloud.storage.object.v1.finalized" \
    --event-filters="bucket=${BUCKET_NAME}" \
    --service-account="${PROJECT_ID}@appspot.gserviceaccount.com" 2>/dev/null || \
gcloud eventarc triggers create "$TRIGGER_NAME" \
    --location="$REGION" \
    --destination-run-service="$RUN_RECEIVER" \
    --destination-run-region="$REGION" \
    --event-filters="type=google.cloud.storage.object.v1.finalized" \
    --event-filters="bucket=${BUCKET_NAME}"
```

---

## 🧪 Step 4: Test Event Triggering

```bash
# Upload a test file to the bucket
echo "Event payload data" > test-event.txt
gcloud storage cp test-event.txt "gs://${BUCKET_NAME}/test-event.txt"
rm -f test-event.txt

# Inspect Cloud Run logs to verify event receipt
gcloud logging read "resource.type=\"cloud_run_revision\" AND resource.labels.service_name=\"$RUN_RECEIVER\"" \
    --limit=5 \
    --freshness=5m
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Eventarc Trigger
gcloud eventarc triggers delete "$TRIGGER_NAME" --location="$REGION" --quiet

# 2. Delete Cloud Run Service
gcloud run services delete "$RUN_RECEIVER" --region="$REGION" --quiet

# 3. Delete Bucket
gcloud storage rm --recursive "gs://${BUCKET_NAME}"

echo "✅ Lab 18 Teardown Completed Successfully!"
```
