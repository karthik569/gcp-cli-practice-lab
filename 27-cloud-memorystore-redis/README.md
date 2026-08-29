# ⚡ Lab 27: Cloud Memorystore (Managed Redis)

## 🎯 Objective
Master low-latency in-memory caching with Google Cloud Memorystore for Redis:
1. Provision a lightweight **Redis Instance** (Basic Tier, 1GB capacity).
2. Configure custom Redis parameters (e.g., `maxmemory-policy=allkeys-lru`).
3. Retrieve internal IP and port endpoints.
4. Clean up the Redis instance to prevent running costs.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export REDIS_INSTANCE="app-cache-redis"

gcloud services enable redis.googleapis.com
```

---

## 🚀 Step 2: Provision Memorystore Redis

```bash
gcloud redis instances create "$REDIS_INSTANCE" \
    --size=1 \
    --region="$REGION" \
    --tier="BASIC" \
    --redis-version="redis_7_0" \
    --redis-config="maxmemory-policy=allkeys-lru" \
    --network="default"
```

---

## ⚙️ Step 3: Update Redis Configurations

```bash
# Update timeout parameter dynamically
gcloud redis instances update "$REDIS_INSTANCE" \
    --region="$REGION" \
    --update-redis-config="timeout=300"
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. Describe Redis instance host and port
gcloud redis instances describe "$REDIS_INSTANCE" --region="$REGION" --format="json(name,host,port,currentLocationId,state)"

# 2. List all Redis instances
gcloud redis instances list --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!WARNING]
> Memorystore instances are billed per provisioned GB per hour. Delete immediately when finished:

```bash
gcloud redis instances delete "$REDIS_INSTANCE" --region="$REGION" --quiet

echo "✅ Lab 27 Teardown Completed Successfully!"
```
