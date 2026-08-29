#!/usr/bin/env bash
# Source this file in Termux: source ./scripts/set-env.sh <your-project-id>

if [ -z "$1" ] && [ -z "$PROJECT_ID" ]; then
    echo "⚠️  Usage: source ./scripts/set-env.sh <PROJECT_ID> [REGION] [ZONE]"
    echo "Example: source ./scripts/set-env.sh my-gcp-practice-123 us-central1 us-central1-a"
    return 1 2>/dev/null || exit 1
fi

if [ -n "$1" ]; then
    export PROJECT_ID="$1"
fi

export REGION="${2:-us-central1}"
export ZONE="${3:-${REGION}-a}"

gcloud config set project "$PROJECT_ID" --quiet
gcloud config set compute/region "$REGION" --quiet
gcloud config set compute/zone "$ZONE" --quiet

echo "=========================================="
echo "✅ GCP Environment Configured for Termux"
echo "Project ID : $PROJECT_ID"
echo "Region     : $REGION"
echo "Zone       : $ZONE"
echo "User       : $(gcloud config get-value account 2>/dev/null)"
echo "=========================================="
