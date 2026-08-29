# 🌊 Lab 33: Cloud Dataflow (Serverless Apache Beam Pipelines)

## 🎯 Objective
Master stream and batch processing pipelines with Google Cloud Dataflow:
1. Launch a Google-provided **Dataflow Flex Template Job** from CLI.
2. Inspect pipeline graph, execution stage metrics, and worker autoscaling.
3. Drain or cancel active Dataflow jobs via `gcloud dataflow`.
4. Clean up pipeline temp buckets and output.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export JOB_NAME="wordcount-sample-job-${RANDOM}"
export BUCKET_NAME="dataflow-stage-${PROJECT_ID}-$RANDOM"

gcloud services enable \
    dataflow.googleapis.com \
    storage.googleapis.com \
    compute.googleapis.com
```

---

## 🚀 Step 2: Create Staging Bucket & Launch Template

### 1. Create Staging Bucket
```bash
gcloud storage buckets create "gs://${BUCKET_NAME}" --location="$REGION"
```

### 2. Run WordCount Dataflow Template
```bash
gcloud dataflow jobs run "$JOB_NAME" \
    --gcs-location="gs://dataflow-templates/latest/Word_Count" \
    --region="$REGION" \
    --staging-location="gs://${BUCKET_NAME}/staging" \
    --parameters="inputFile=gs://apache-beam-samples/shakespeare/kinglear.txt,output=gs://${BUCKET_NAME}/counts/output"
```

---

## 🔍 Step 3: Monitor Dataflow Pipeline

```bash
# 1. List active Dataflow jobs
gcloud dataflow jobs list --region="$REGION"

# 2. Get Job ID
export JOB_ID=$(gcloud dataflow jobs list --region="$REGION" --filter="name:$JOB_NAME" --format="value(id)")

# 3. View pipeline execution state
gcloud dataflow jobs show "$JOB_ID" --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Cancel or Drain Dataflow Job (if still running)
gcloud dataflow jobs cancel "$JOB_ID" --region="$REGION" 2>/dev/null || echo "Job already finished"

# 2. Delete Staging Bucket & Results
gcloud storage rm --recursive "gs://${BUCKET_NAME}"

echo "✅ Lab 33 Teardown Completed Successfully!"
```
