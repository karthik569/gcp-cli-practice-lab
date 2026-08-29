# ⏰ Lab 16: Cloud Scheduler (Serverless Cron Automation)

## 🎯 Objective
Master serverless recurring cron jobs with Google Cloud Scheduler:
1. Create a cron job targeting an HTTP endpoint.
2. Create a cron job publishing periodic messages to a Pub/Sub topic.
3. Trigger scheduled jobs manually on-demand from Termux CLI.
4. Pause, resume, and cleanly delete scheduler jobs.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export JOB_HTTP="cron-health-check"
export JOB_PUBSUB="cron-telemetry-ping"
export CRON_TOPIC="system-heartbeats"

gcloud services enable \
    cloudscheduler.googleapis.com \
    pubsub.googleapis.com
```

---

## 🚀 Step 2: Create Scheduled Jobs

### 1. Create HTTP Cron Job (Every 10 minutes)
```bash
gcloud scheduler jobs create http "$JOB_HTTP" \
    --location="$REGION" \
    --schedule="*/10 * * * *" \
    --uri="https://httpbin.org/get" \
    --http-method="GET" \
    --time-zone="Etc/UTC" \
    --description="Periodic health probe"
```

### 2. Create Pub/Sub Cron Job (Every hour on the hour)
```bash
# Create target topic
gcloud pubsub topics create "$CRON_TOPIC"

# Create scheduler job
gcloud scheduler jobs create pubsub "$JOB_PUBSUB" \
    --location="$REGION" \
    --schedule="0 * * * *" \
    --topic="$CRON_TOPIC" \
    --message-body='{"event": "hourly_heartbeat", "source": "cloud-scheduler"}' \
    --time-zone="Etc/UTC"
```

---

## ⚡ Step 3: Trigger & Manage Jobs

```bash
# 1. Trigger HTTP job manually on-demand
gcloud scheduler jobs run "$JOB_HTTP" --location="$REGION"

# 2. Pause HTTP job
gcloud scheduler jobs pause "$JOB_HTTP" --location="$REGION"

# 3. Resume HTTP job
gcloud scheduler jobs resume "$JOB_HTTP" --location="$REGION"

# 4. List all scheduler jobs
gcloud scheduler jobs list --location="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Scheduler Jobs
gcloud scheduler jobs delete "$JOB_HTTP" --location="$REGION" --quiet
gcloud scheduler jobs delete "$JOB_PUBSUB" --location="$REGION" --quiet

# 2. Delete Topic
gcloud pubsub topics delete "$CRON_TOPIC" --quiet

echo "✅ Lab 16 Teardown Completed Successfully!"
```
