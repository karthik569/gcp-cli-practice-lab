# 🏗️ Lab 10: CI/CD & Artifact Registry

## 🎯 Objective
Master container image management and cloud-native CI/CD builds without needing a local Docker daemon on Android/Termux:
1. Create a secure, regional **Artifact Registry Repository** for Docker containers.
2. Build and push container images directly using **Cloud Build** from local source files in Termux.
3. List, inspect, and tag container images in Artifact Registry.
4. Clean up registry packages and build logs.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export REPO_NAME="app-containers"
export IMAGE_NAME="quick-api"

# Enable Artifact Registry & Cloud Build APIs
gcloud services enable \
    artifactregistry.googleapis.com \
    cloudbuild.googleapis.com
```

---

## 🚀 Step 2: Create Artifact Registry Repository

```bash
gcloud artifacts repositories create "$REPO_NAME" \
    --repository-format=docker \
    --location="$REGION" \
    --description="Docker container repository for practice lab"
```

---

## ⚡ Step 3: Build & Push Image via Cloud Build (No local Docker required)

Since running Docker directly on Android/Termux is limited, you can submit source code to Google Cloud Build to build and push images in the cloud!

### 1. Create a Simple App & Dockerfile
```bash
mkdir -p /tmp/gcp_build_src && cd /tmp/gcp_build_src

cat << 'EOF' > Dockerfile
FROM alpine:3.19
RUN apk add --no-cache curl
CMD ["echo", "Container built successfully in Cloud Build and deployed via Termux!"]
EOF
```

### 2. Submit Build to Cloud Build
```bash
export IMAGE_TAG="${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO_NAME}/${IMAGE_NAME}:v1.0"

gcloud builds submit \
    --tag "$IMAGE_TAG" \
    --region="$REGION" \
    /tmp/gcp_build_src
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. List Artifact Registry repositories
gcloud artifacts repositories list --location="$REGION"

# 2. List Docker packages / images in repository
gcloud artifacts docker images list "${REGION}-docker.pkg.dev/${PROJECT_ID}/${REPO_NAME}"

# 3. View recent Cloud Build execution history
gcloud builds list --limit=5
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Artifact Registry repository and all stored container images
gcloud artifacts repositories delete "$REPO_NAME" \
    --location="$REGION" \
    --quiet

# 2. Clean up temporary source directory
rm -rf /tmp/gcp_build_src

echo "✅ Lab 10 Teardown Completed Successfully!"
```
