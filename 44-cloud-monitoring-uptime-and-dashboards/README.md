# 📡 Lab 44: Cloud Monitoring Uptime Checks & Alert Channels

## 🎯 Objective
Master automated site reliability monitoring with Google Cloud Monitoring:
1. Create a **Notification Channel** (e.g., Email or Webhook).
2. Configure a synthetic global **Uptime Check** probing an HTTP endpoint.
3. Configure an **Alert Policy** triggering notifications upon downtime.
4. Clean up alert policies, channels, and uptime checks.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export CHECK_NAME="public-web-uptime"
export USER_EMAIL=$(gcloud config get-value account)

gcloud services enable monitoring.googleapis.com
```

---

## 📧 Step 2: Create Notification Channel & Alert Policy

### 1. Create Email Notification Channel
```bash
cat << EOF > channel.json
{
  "type": "email",
  "displayName": "DevOps OnCall",
  "description": "Primary oncall notification",
  "labels": {
    "email_address": "${USER_EMAIL}"
  }
}
EOF

export ACCESS_TOKEN=$(gcloud auth print-access-token)

export CHANNEL_ID=$(curl -s -X POST \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    "https://monitoring.googleapis.com/v3/projects/${PROJECT_ID}/notificationChannels" \
    -d @channel.json | jq -r '.name')

echo "Created Channel: $CHANNEL_ID"
rm -f channel.json
```

---

## 🌐 Step 3: Create Synthetic Uptime Check

```bash
cat << EOF > uptime.json
{
  "displayName": "${CHECK_NAME}",
  "monitoredResource": {
    "type": "uptime_url",
    "labels": {
      "host": "google.com"
    }
  },
  "httpCheck": {
    "path": "/",
    "port": 443,
    "useSsl": true,
    "validateSsl": true
  },
  "period": "300s",
  "timeout": "10s"
}
EOF

export CHECK_RESOURCE=$(curl -s -X POST \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    "https://monitoring.googleapis.com/v3/projects/${PROJECT_ID}/uptimeCheckConfigs" \
    -d @uptime.json | jq -r '.name')

echo "Created Uptime Check: $CHECK_RESOURCE"
rm -f uptime.json
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Uptime Check
curl -s -X DELETE \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    "https://monitoring.googleapis.com/v3/${CHECK_RESOURCE}"

# 2. Delete Notification Channel
curl -s -X DELETE \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    "https://monitoring.googleapis.com/v3/${CHANNEL_ID}"

echo "✅ Lab 44 Teardown Completed Successfully!"
```
