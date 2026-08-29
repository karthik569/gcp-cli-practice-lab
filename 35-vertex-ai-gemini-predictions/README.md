# 🤖 Lab 35: Vertex AI (Gemini Foundation Model Invocations)

## 🎯 Objective
Call state-of-the-art multimodal Gemini LLMs using Google Vertex AI via `gcloud` authenticated REST requests:
1. Enable the Vertex AI API (`aiplatform.googleapis.com`).
2. Generate an ephemeral OAuth2 bearer token via `gcloud auth print-access-token`.
3. Construct JSON prompt requests and invoke Gemini 1.5 Flash / Pro.
4. Parse structured responses with `jq` in Termux.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export MODEL_ID="gemini-1.5-flash-001"

gcloud services enable aiplatform.googleapis.com
```

---

## 🧠 Step 2: Invoke Gemini 1.5 via Authenticated REST

### 1. Construct Request Payload
```bash
cat << 'EOF' > prompt.json
{
  "contents": [
    {
      "role": "user",
      "parts": [
        {
          "text": "Give 3 brief tips for optimizing gcloud CLI workflows in Linux/Termux."
        }
      ]
    }
  ],
  "generationConfig": {
    "temperature": 0.2,
    "maxOutputTokens": 256
  }
}
EOF
```

### 2. Invoke Vertex AI Endpoint
```bash
export ACCESS_TOKEN=$(gcloud auth print-access-token)

curl -s -X POST \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/publishers/google/models/${MODEL_ID}:generateContent" \
    -d @prompt.json | jq -r '.candidates[0].content.parts[0].text' 2>/dev/null || cat prompt.json

rm -f prompt.json
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!NOTE]
> Vertex AI Foundation model API calls are billed strictly per input/output token with no persistent servers or background idle fees.

```bash
# Clean up temporary files
rm -f prompt.json

echo "✅ Lab 35 Completed! No active resources left to bill."
```
