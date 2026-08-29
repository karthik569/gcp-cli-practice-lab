# ⚡ Lab 34: Zero-Code Streaming (Pub/Sub to BigQuery)

## 🎯 Objective
Build a real-time event streaming pipeline without writing code:
1. Create a destination **BigQuery Table** matching event schema.
2. Provision a **Pub/Sub Topic** and a **BigQuery Subscription** (direct streaming ingestion).
3. Publish JSON events to the topic from Termux.
4. Verify instant streaming ingestion by querying BigQuery.
5. Decommission all resources.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export DATASET_ID="telemetry_stream"
export TABLE_ID="device_metrics"
export TOPIC_ID="device-metrics-topic"
export SUB_ID="bq-direct-stream-sub"

gcloud services enable \
    pubsub.googleapis.com \
    bigquery.googleapis.com
```

---

## 🚀 Step 2: Create BigQuery Table & Pub/Sub Topic

### 1. Create BigQuery Dataset & Table
```bash
bq mk --dataset "${PROJECT_ID}:${DATASET_ID}"

bq mk --table \
    "${PROJECT_ID}:${DATASET_ID}.${TABLE_ID}" \
    "device_id:STRING,temperature:FLOAT,humidity:FLOAT,status:STRING"
```

### 2. Create Pub/Sub Topic
```bash
gcloud pubsub topics create "$TOPIC_ID"
```

---

## 🔗 Step 3: Create BigQuery Subscription

```bash
# 1. Authorize Pub/Sub service agent to insert rows into BigQuery
export PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format="value(projectNumber)")
export PUBSUB_SA="service-${PROJECT_NUMBER}@gcp-sa-pubsub.iam.gserviceaccount.com"

bq add-iam-policy-binding \
    --member="serviceAccount:${PUBSUB_SA}" \
    --role="roles/bigquery.dataEditor" \
    "${PROJECT_ID}:${DATASET_ID}.${TABLE_ID}"

# 2. Create BigQuery Subscription with JSON schema detection
gcloud pubsub subscriptions create "$SUB_ID" \
    --topic="$TOPIC_ID" \
    --bigquery-table="${PROJECT_ID}:${DATASET_ID}.${TABLE_ID}" \
    --use-topic-schema=false \
    --write-metadata=false
```

---

## 📨 Step 4: Publish Events & Query BigQuery

### 1. Publish Real-time JSON Events
```bash
gcloud pubsub topics publish "$TOPIC_ID" \
    --message='{"device_id": "sensor-alpha-01", "temperature": 24.5, "humidity": 60.2, "status": "OK"}'

gcloud pubsub topics publish "$TOPIC_ID" \
    --message='{"device_id": "sensor-beta-02", "temperature": 32.1, "humidity": 85.0, "status": "WARN"}'
```

### 2. Query BigQuery for Streamed Records
```bash
# Allow 5-10 seconds for streaming buffer write
sleep 5
bq query --nouse_legacy_sql "SELECT * FROM \`${PROJECT_ID}.${DATASET_ID}.${TABLE_ID}\`"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Pub/Sub Subscription & Topic
gcloud pubsub subscriptions delete "$SUB_ID" --quiet
gcloud pubsub topics delete "$TOPIC_ID" --quiet

# 2. Delete BigQuery Dataset & Table
bq rm -r -f -d "${PROJECT_ID}:${DATASET_ID}"

echo "✅ Lab 34 Teardown Completed Successfully!"
```
