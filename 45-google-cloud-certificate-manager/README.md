# 🔒 Lab 45: Google Cloud Certificate Manager (TLS/SSL Automation)

## 🎯 Objective
Master enterprise SSL/TLS certificate lifecycle management at scale:
1. Create a **DNS Authorization** for automated ACME domain verification.
2. Provision a Google-managed **TLS Certificate**.
3. Create a **Certificate Map** and bind certificate entries.
4. Clean up certificate maps and DNS authorizations.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export DOMAIN="api.examplecorp.com"
export AUTH_NAME="dns-auth-api"
export CERT_NAME="managed-tls-cert"
export MAP_NAME="global-cert-map"

gcloud services enable certificatemanager.googleapis.com
```

---

## 🚀 Step 2: Create DNS Authorization & Certificate

### 1. Create DNS Authorization
```bash
gcloud certificate-manager dns-authorizations create "$AUTH_NAME" \
    --domain="$DOMAIN" \
    --description="DNS authorization for domain verification"
```

### 2. Create Google-Managed Certificate
```bash
gcloud certificate-manager certificates create "$CERT_NAME" \
    --domains="$DOMAIN" \
    --dns-authorizations="$AUTH_NAME" \
    --description="Auto-renewing TLS cert"
```

---

## 🗺️ Step 3: Create Certificate Map

```bash
# 1. Create Certificate Map
gcloud certificate-manager maps create "$MAP_NAME"

# 2. Add Certificate Map Entry
gcloud certificate-manager maps entries create "${MAP_NAME}-entry" \
    --map="$MAP_NAME" \
    --certificates="$CERT_NAME" \
    --hostname="$DOMAIN"
```

---

## 🔍 Step 4: Verification Checklist

```bash
# 1. Inspect DNS authorization record required to add to your DNS provider
gcloud certificate-manager dns-authorizations describe "$AUTH_NAME" --format="json(dnsResourceRecord)"

# 2. Check certificate provisioning status
gcloud certificate-manager certificates describe "$CERT_NAME" --format="value(managed.state)"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete Map Entry and Map
gcloud certificate-manager maps entries delete "${MAP_NAME}-entry" --map="$MAP_NAME" --quiet
gcloud certificate-manager maps delete "$MAP_NAME" --quiet

# 2. Delete Certificate
gcloud certificate-manager certificates delete "$CERT_NAME" --quiet

# 3. Delete DNS Authorization
gcloud certificate-manager dns-authorizations delete "$AUTH_NAME" --quiet

echo "✅ Lab 45 Teardown Completed Successfully!"
```
