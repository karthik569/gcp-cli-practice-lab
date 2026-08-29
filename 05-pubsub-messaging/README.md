# 📬 Lab 05: Cloud Pub/Sub Event-Driven Messaging

## 🎯 Objective
Master Google Cloud Pub/Sub CLI operations:
1. Create Topics and configure message storage policies.
2. Create **Pull Subscriptions** with custom acknowledgment deadlines.
3. Configure **Message Filtering** (route messages based on custom attributes).
4. Setup **Dead-Letter Topics (DLQ)** to handle unprocessable poisoned messages.
5. Publish messages with attributes and pull/acknowledge messages via CLI.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export TOPIC_MAIN="order-events-topic"
export TOPIC_DLQ="order-events-dlq"
export SUB_ALL="order-events-all-sub"
export SUB_PREMIUM="order-events-premium-sub"
export SUB_DLQ="order-events-dlq-sub"

# Enable Pub/Sub API
gcloud services enable pubsub.googleapis.com
```

---

## 🚀 Step 2: Create Topics & Subscriptions

### 1. Create Main Topic & Dead-Letter Topic
```bash
gcloud pubsub topics create "$TOPIC_MAIN"
gcloud pubsub topics create "$TOPIC_DLQ"
```

### 2. Create Dead-Letter Queue Subscription
```bash
gcloud pubsub subscriptions create "$SUB_DLQ" \
    --topic="$TOPIC_DLQ" \
    --ack-deadline=60
```

### 3. Create Main Subscription with Dead-Letter Policy
```bash
# Grant Pub/Sub service agent publisher permission to DLQ topic
export PUBSUB_SERVICE_ACCOUNT="service-${PROJECT_NUMBER}@gcp-sa-pubsub.iam.gserviceaccount.com"

gcloud pubsub subscriptions create "$SUB_ALL" \
    --topic="$TOPIC_MAIN" \
    --ack-deadline=20 \
    --message-retention-duration=1d \
    --dead-letter-topic="$TOPIC_DLQ" \
    --max-delivery-attempts=5
```

### 4. Create Filtered Subscription (Premium Customers Only)
Create a subscription that only receives messages where attribute `tier = 'premium'`:
```bash
gcloud pubsub subscriptions create "$SUB_PREMIUM" \
    --topic="$TOPIC_MAIN" \
    --message-filter='attributes.tier = "premium"'
```

---

## 📨 Step 3: Publish Messages

### 1. Publish Regular Message (Standard Tier)
```bash
gcloud pubsub topics publish "$TOPIC_MAIN" \
    --message="Standard User Order: #1001" \
    --attribute="tier=standard,source=mobile"
```

### 2. Publish High-Priority Message (Premium Tier)
```bash
gcloud pubsub topics publish "$TOPIC_MAIN" \
    --message="Premium User Order: #1002 (VIP)" \
    --attribute="tier=premium,source=termux"
```

---

## 📥 Step 4: Pull & Acknowledge Messages

### 1. Pull from General Subscription
```bash
gcloud pubsub subscriptions pull "$SUB_ALL" --auto-ack --limit=5
```

### 2. Pull from Filtered Subscription (Notice only the Premium message was routed here!)
```bash
gcloud pubsub subscriptions pull "$SUB_PREMIUM" --auto-ack --limit=5
```

---

## 🔍 Verification Checklist

```bash
# 1. List topics
gcloud pubsub topics list

# 2. List subscriptions
gcloud pubsub subscriptions list

# 3. View subscription details
gcloud pubsub subscriptions describe "$SUB_PREMIUM"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Subscriptions
gcloud pubsub subscriptions delete "$SUB_ALL" "$SUB_PREMIUM" "$SUB_DLQ" --quiet

# 2. Delete Topics
gcloud pubsub topics delete "$TOPIC_MAIN" "$TOPIC_DLQ" --quiet

echo "✅ Lab 05 Teardown Completed Successfully!"
```
