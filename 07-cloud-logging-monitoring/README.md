# 📊 Lab 07: Cloud Observability (Logging & Monitoring)

## 🎯 Objective
Master observability and operational diagnostics with `gcloud`:
1. Write custom log entries and execute advanced **Cloud Logging queries** via CLI.
2. Create **Log-based Metrics** to count specific error occurrences.
3. Configure a **Cloud Logging Sink** to route audit/critical logs to Cloud Storage.
4. Inspect project metrics and monitoring configurations.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export LOG_NAME="termux-app-log"
export METRIC_NAME="error_count_metric"
export SINK_NAME="error-audit-sink"
export AUDIT_BUCKET="audit-logs-${PROJECT_ID}-$RANDOM"

# Enable Logging & Monitoring APIs
gcloud services enable \
    logging.googleapis.com \
    monitoring.googleapis.com \
    storage.googleapis.com
```

---

## 📝 Step 2: Write & Query Custom Logs

### 1. Write Structured Logs from Termux CLI
```bash
# Write INFO log
gcloud logging write "$LOG_NAME" "User payment initiated" \
    --severity=INFO \
    --payload-type=text

# Write ERROR log with structured JSON payload
gcloud logging write "$LOG_NAME" \
    '{"event": "payment_failure", "user_id": "usr_99", "code": 500, "reason": "Insufficient funds"}' \
    --severity=ERROR \
    --payload-type=json
```

### 2. Query Logs Using Logging Query Language (LQL)
```bash
# Filter logs written in the last 15 minutes with severity >= ERROR
gcloud logging read "logName:\"logs/${LOG_NAME}\" AND severity>=ERROR" \
    --limit=5 \
    --freshness=15m \
    --format="table(timestamp,severity,jsonPayload.event,jsonPayload.reason)"
```

---

## 📈 Step 3: Create Log-based Metrics

Create a metric that counts occurrences of ERROR logs for `termux-app-log`:

```bash
gcloud logging metrics create "$METRIC_NAME" \
    --description="Counts payment failure errors in app logs" \
    --log-filter="logName:\"logs/${LOG_NAME}\" AND severity>=ERROR"
```

---

## 🚰 Step 4: Configure Cloud Logging Sink (Log Export)

Export critical error logs automatically into a GCS storage bucket:

### 1. Create Destination Bucket
```bash
gcloud storage buckets create "gs://${AUDIT_BUCKET}" --location="us-central1"
```

### 2. Create Logging Sink
```bash
gcloud logging sinks create "$SINK_NAME" \
    "storage.googleapis.com/${AUDIT_BUCKET}" \
    --log-filter="severity>=ERROR"
```

### 3. Grant Sink Writer Identity Bucket Permissions
```bash
export SINK_WRITER=$(gcloud logging sinks describe "$SINK_NAME" --format="value(writerIdentity)")

gcloud storage buckets add-iam-policy-binding "gs://${AUDIT_BUCKET}" \
    --member="$SINK_WRITER" \
    --role="roles/storage.objectCreator"
```

---

## 🔍 Verification Checklist

```bash
# 1. List custom logging metrics
gcloud logging metrics list

# 2. Describe logging sink
gcloud logging sinks describe "$SINK_NAME"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Logging Sink
gcloud logging sinks delete "$SINK_NAME" --quiet

# 2. Delete Log-based Metric
gcloud logging metrics delete "$METRIC_NAME" --quiet

# 3. Delete Audit Bucket
gcloud storage rm --recursive "gs://${AUDIT_BUCKET}"

# 4. Delete Log entries
gcloud logging logs delete "$LOG_NAME" --quiet

echo "✅ Lab 07 Teardown Completed Successfully!"
```
