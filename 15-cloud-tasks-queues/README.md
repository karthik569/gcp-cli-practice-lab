# 📋 Lab 15: Cloud Tasks & Asynchronous Execution

## 🎯 Objective
Master queue-based background task execution with Google Cloud Tasks:
1. Create a Cloud Tasks queue with rate-limiting and retry policies.
2. Schedule HTTP target tasks with delayed execution.
3. Pause, resume, and purge queues via `gcloud`.
4. Monitor task execution and cleanly delete queues.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export QUEUE_NAME="email-dispatcher-queue"

gcloud services enable cloudtasks.googleapis.com
```

---

## 🚀 Step 2: Create & Configure Queue

Create a queue that limits dispatches to 5 per second, max 2 concurrent dispatches, and max 3 retry attempts:

```bash
gcloud tasks queues create "$QUEUE_NAME" \
    --location="$REGION" \
    --max-dispatches-per-second=5 \
    --max-concurrent-dispatches=2 \
    --max-attempts=3 \
    --min-backoff=5s \
    --max-backoff=60s
```

---

## 📨 Step 3: Create Delayed HTTP Task

Create a task scheduled to execute 60 seconds from now calling an HTTP endpoint:

```bash
# Schedule task 60s in the future
export SCHEDULE_TIME=$(date -u -d '+60 seconds' +%Y-%m-%dT%H:%M:%SZ 2>/dev/null || date -u -v+60S +%Y-%m-%dT%H:%M:%SZ)

gcloud tasks create-http-task \
    --queue="$QUEUE_NAME" \
    --location="$REGION" \
    --url="https://httpbin.org/post" \
    --method="POST" \
    --header="Content-Type: application/json" \
    --body-content='{"userId": "user_42", "event": "send_welcome_email"}' \
    --schedule-time="$SCHEDULE_TIME"
```

---

## ⚙️ Step 4: Queue Operations (Pause, Resume, Purge)

```bash
# 1. List active tasks in queue
gcloud tasks list --queue="$QUEUE_NAME" --location="$REGION"

# 2. Pause queue processing
gcloud tasks queues pause "$QUEUE_NAME" --location="$REGION"

# 3. Resume queue processing
gcloud tasks queues resume "$QUEUE_NAME" --location="$REGION"

# 4. Purge all pending tasks in queue
gcloud tasks queues purge "$QUEUE_NAME" --location="$REGION" --quiet
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete the queue
gcloud tasks queues delete "$QUEUE_NAME" --location="$REGION" --quiet

echo "✅ Lab 15 Teardown Completed Successfully!"
```
