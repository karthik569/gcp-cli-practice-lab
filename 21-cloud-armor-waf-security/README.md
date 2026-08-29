# 🛡️ Lab 21: Cloud Armor WAF & Rate Limiting

## 🎯 Objective
Master web application security and DDoS protection with Google Cloud Armor:
1. Create a **Cloud Armor Security Policy**.
2. Configure **IP Blacklisting / Whitelisting** rules.
3. Configure **Rate Limiting** (throttle clients exceeding request thresholds).
4. Apply pre-configured OWASP WAF rules (SQL Injection & Cross-Site Scripting).
5. Clean up security policies.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export POLICY_NAME="edge-security-policy"

gcloud services enable compute.googleapis.com
```

---

## 🚀 Step 2: Create Cloud Armor Policy & Rules

### 1. Create Base Security Policy
```bash
gcloud compute security-policies create "$POLICY_NAME" \
    --description="Enterprise WAF and DDoS rate limiting policy"
```

### 2. Block Malicious IP Range (Priority 1000)
```bash
gcloud compute security-policies rules create 1000 \
    --security-policy="$POLICY_NAME" \
    --action="deny-403" \
    --src-ip-ranges="198.51.100.0/24" \
    --description="Block known malicious subnet"
```

### 3. Add Pre-configured OWASP SQL Injection (SQLi) Protection Rule
```bash
gcloud compute security-policies rules create 2000 \
    --security-policy="$POLICY_NAME" \
    --expression="evaluatePreconfiguredExpr('sqli-v33-stable')" \
    --action="deny-403" \
    --description="Block OWASP SQLi attacks"
```

### 4. Configure Rate Limiting Rule (Max 100 req/min per client IP)
```bash
gcloud compute security-policies rules create 3000 \
    --security-policy="$POLICY_NAME" \
    --expression="true" \
    --action="rate-based-ban" \
    --rate-limit-threshold-count=100 \
    --rate-limit-threshold-interval-sec=60 \
    --conform-action="allow" \
    --exceed-action="deny-429" \
    --enforce-on-key="IP" \
    --ban-duration-sec=300 \
    --description="Throttle clients exceeding 100 req/min"
```

---

## 🔍 Step 3: Verification Checklist

```bash
# Describe all rules in the security policy
gcloud compute security-policies describe "$POLICY_NAME"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete Cloud Armor Security Policy
gcloud compute security-policies delete "$POLICY_NAME" --quiet

echo "✅ Lab 21 Teardown Completed Successfully!"
```
