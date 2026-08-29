# ⏳ Lab 14: Google Cloud Batch (Containerized Jobs)

## 🎯 Objective
Learn how to orchestrate high-throughput batch compute jobs with Google Cloud Batch:
1. Define a multi-task containerized Batch Job using JSON.
2. Submit and run the job on Spot VMs via `gcloud batch`.
3. Inspect task execution status, logs, and task lifecycle.
4. Clean up batch job records.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export JOB_NAME="termux-batch-job-${RANDOM}"

# Enable Batch & Compute APIs
gcloud services enable \
    batch.googleapis.com \
    compute.googleapis.com \
    logging.googleapis.com
```

---

## 🚀 Step 2: Define & Submit Batch Job

### 1. Create Job Definition JSON
Create a job that runs 3 parallel tasks using an Alpine container:
```bash
cat << 'EOF' > batch-job.json
{
  "taskGroups": [
    {
      "taskSpec": {
        "runnables": [
          {
            "container": {
              "imageUri": "alpine:3.19",
              "commands": ["/bin/sh", "-c", "echo 'Hello from Batch Task Index:' $BATCH_TASK_INDEX 'on host:' $(hostname) && sleep 5"]
            }
          }
        ],
        "computeResource": {
          "cpuMilli": 1000,
          "memoryMib": 512
        }
      },
      "taskCount": 3,
      "parallelism": 3
    }
  ],
  "allocationPolicy": {
    "instances": [
      {
        "policy": {
          "provisioningModel": "SPOT",
          "machineType": "e2-micro"
        }
      }
    ]
  },
  "logsPolicy": {
    "destination": "CLOUD_LOGGING"
  }
}
EOF
```

### 2. Submit the Batch Job
```bash
gcloud batch jobs submit "$JOB_NAME" \
    --location="$REGION" \
    --config=batch-job.json

rm -f batch-job.json
```

---

## 🔍 Step 3: Monitor & Verify Execution

```bash
# 1. View job execution status
gcloud batch jobs describe "$JOB_NAME" --location="$REGION" --format="value(status.state)"

# 2. List tasks inside the job
gcloud batch tasks list --job="$JOB_NAME" --location="$REGION"

# 3. Read Cloud Batch logs
gcloud logging read "resource.type=\"batch.googleapis.com/Job\" AND resource.labels.job_id=\"$JOB_NAME\"" \
    --limit=10 \
    --format="table(timestamp,textPayload)"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete the batch job record (VMs are automatically destroyed upon job completion)
gcloud batch jobs delete "$JOB_NAME" --location="$REGION" --quiet

echo "✅ Lab 14 Teardown Completed Successfully!"
```
