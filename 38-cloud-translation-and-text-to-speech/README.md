# 🌐 Lab 38: Cloud Translation & Text-to-Speech APIs

## 🎯 Objective
Practice multilingual language and speech synthesis using Google Cloud AI APIs:
1. Translate multi-language text payloads using the **Cloud Translation API (v2/v3)**.
2. Synthesize natural human speech with **Cloud Text-to-Speech (TTS)**.
3. Decode base64 audio data into an MP3 file directly in Termux.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)

gcloud services enable \
    translate.googleapis.com \
    texttospeech.googleapis.com
```

---

## 🌍 Step 2: Cloud Translation API

Translate English text to Spanish, French, and Japanese:

```bash
export ACCESS_TOKEN=$(gcloud auth print-access-token)

# Translate to Spanish (es)
curl -s -X POST \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    "https://translation.googleapis.com/language/translate/v2" \
    -d '{
      "q": ["Hello world! Welcome to Google Cloud on Termux."],
      "target": "es"
    }' | jq -r '.data.translations[0].translatedText'
```

---

## 🎙️ Step 3: Cloud Text-to-Speech (TTS)

Synthesize voice audio and save as an MP3 file in Termux:

```bash
cat << 'EOF' > tts_request.json
{
  "input": {
    "text": "Antigravity and Google Cloud CLI running directly on Android Termux."
  },
  "voice": {
    "languageCode": "en-US",
    "ssmlGender": "NEUTRAL"
  },
  "audioConfig": {
    "audioEncoding": "MP3"
  }
}
EOF

# Call TTS API and decode base64 audio content to mp3
curl -s -X POST \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -H "Content-Type: application/json" \
    "https://texttospeech.googleapis.com/v1/text:synthesize" \
    -d @tts_request.json | jq -r '.audioContent' | base64 -d > speech_output.mp3

rm -f tts_request.json
echo "Generated audio file: $(pwd)/speech_output.mp3"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
rm -f tts_request.json speech_output.mp3
echo "✅ Lab 38 Completed!"
```
