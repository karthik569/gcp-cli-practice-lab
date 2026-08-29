# ⚡ Lab 32: Dataproc Serverless (Spark Batch Jobs)

## 🎯 Objective
Run serverless Apache Spark workloads without managing Hadoop/Spark clusters:
1. Author a lightweight PySpark computation script in Termux.
2. Submit a **Dataproc Serverless Spark Batch** using `gcloud dataproc batches`.
3. Monitor Spark driver execution and job output in Cloud Logging.
4. Clean up batch job records.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export BATCH_ID="pi-calc-spark-${RANDOM}"
export SCRIPT_BUCKET="spark-src-${PROJECT_ID}-$RANDOM"

gcloud services enable \
    dataproc.googleapis.com \
    storage.googleapis.com
```

---

## 🚀 Step 2: Upload PySpark Script to GCS

### 1. Create Script Locally
```bash
cat << 'EOF' > calculate_pi.py
import sys
from random import random
from operator import add
from pyspark.sql import SparkSession

if __name__ == "__main__":
    spark = SparkSession.builder.appName("PythonPi").getOrCreate()
    partitions = 2
    n = 100000 * partitions

    def f(_):
        x = random() * 2 - 1
        y = random() * 2 - 1
        return 1 if x ** 2 + y ** 2 <= 1 else 0

    count = spark.sparkContext.parallelize(range(1, n + 1), partitions).map(f).reduce(add)
    print(f"### CALCULATED PI VALUE: {4.0 * count / n} ###")
    spark.stop()
EOF
```

### 2. Upload to Staging Bucket
```bash
gcloud storage buckets create "gs://${SCRIPT_BUCKET}" --location="$REGION"
gcloud storage cp calculate_pi.py "gs://${SCRIPT_BUCKET}/calculate_pi.py"
rm -f calculate_pi.py
```

---

## ⚡ Step 3: Submit Dataproc Serverless Batch

```bash
gcloud dataproc batches submit pyspark "gs://${SCRIPT_BUCKET}/calculate_pi.py" \
    --batch="$BATCH_ID" \
    --region="$REGION" \
    --deps-bucket="gs://${SCRIPT_BUCKET}"
```

---

## 🔍 Step 4: Verification & Log Inspection

```bash
# 1. Describe batch execution state
gcloud dataproc batches describe "$BATCH_ID" --region="$REGION" --format="value(state)"

# 2. View Spark driver logs
gcloud dataproc batches wait "$BATCH_ID" --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Dataproc Batch Record
gcloud dataproc batches delete "$BATCH_ID" --region="$REGION" --quiet

# 2. Delete Staging Bucket
gcloud storage rm --recursive "gs://${SCRIPT_BUCKET}"

echo "✅ Lab 32 Teardown Completed Successfully!"
```
