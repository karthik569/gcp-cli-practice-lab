# 👁️ Lab 37: Cloud Vision & Natural Language AI APIs

## 🎯 Objective
Execute pre-trained Google AI APIs directly from Termux:
1. Enable **Cloud Vision** and **Cloud Natural Language** APIs.
2. Perform **Label Detection & Optical Character Recognition (OCR)** on public images.
3. Perform **Sentiment Analysis & Entity Recognition** on text payloads.
4. Parse AI insights using `jq`.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)

gcloud services enable \
    vision.googleapis.com \
    language.googleapis.com
```

---

## 🖼️ Step 2: Cloud Vision API (Label Detection)

```bash
# 1. Prepare Vision API Request with public image
cat << 'EOF' > vision_request.json
{
  "requests": [
    {
      "image": {
        "source": {
          "imageUri": "https://upload.wikimedia.org/wikipedia/commons/thumb/d/d7/Android_robot.svg/512px-Android_robot.svg.png"
        }
      },
      "features": [
        {
          "type": "LABEL_DETECTION",
          "maxResults": 5
        }
      ]
    }
  ]
}
EOF

# 2. Call Vision API
export ACCESS_TOKEN=$(gcloud auth print-access-token)

curl -s -X POST \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    "https://vision.googleapis.com/v1/images:annotate" \
    -d @vision_request.json | jq '.responses[0].labelAnnotations[] | {description: .description, score: .score}'

rm -f vision_request.json
```

---

## 📝 Step 3: Cloud Natural Language API (Sentiment Analysis)

```bash
cat << 'EOF' > nlp_request.json
{
  "document": {
    "type": "PLAIN_TEXT",
    "content": "Google Cloud Platform provides incredible agility, resilience, and excellent developer productivity!"
  },
  "encodingType": "UTF8"
}
EOF

curl -s -X POST \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    "https://language.googleapis.com/v1/documents:analyzeSentiment" \
    -d @nlp_request.json | jq '.documentSentiment'

rm -f nlp_request.json
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!NOTE]
> Pre-trained AI APIs have generous free monthly quotas (first 1,000 units/mo free) and maintain zero idle servers.

```bash
rm -f vision_request.json nlp_request.json
echo "✅ Lab 37 Completed!"
```
