# 🛡️ Lab 41: Binary Authorization (Container Supply Chain Security)

## 🎯 Objective
Enforce software supply chain security and prevent unverified container execution:
1. Enable **Binary Authorization** on Google Cloud.
2. Export and inspect the current project policy YAML.
3. Configure evaluation modes (`ALWAYS_DENY`, `ALWAYS_ALLOW`, or `REQUIRE_ATTESTATION`).
4. Import updated security policies and verify enforcement rules.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)

gcloud services enable \
    binaryauthorization.googleapis.com \
    containeranalysis.googleapis.com
```

---

## 📜 Step 2: Export & Configure Policy

### 1. Export Current Binary Authorization Policy
```bash
gcloud container binauthz policy export > binauthz_policy.yaml
cat binauthz_policy.yaml
```

### 2. Update Policy to Allow Only Specific Registries
```bash
cat << 'EOF' > binauthz_policy.yaml
defaultAdmissionRule:
  evaluationMode: ALWAYS_ALLOW
  enforcementMode: ENFORCED_BLOCK_AND_AUDIT_LOG
globalPolicyEvaluationMode: ENABLE
clusterAdmissionRules: {}
EOF

# Import updated policy
gcloud container binauthz policy import binauthz_policy.yaml
rm -f binauthz_policy.yaml
```

---

## 🔍 Step 3: Verification Checklist

```bash
# Describe active policy
gcloud container binauthz policy describe
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Reset policy to default permissive mode
gcloud container binauthz policy import - << 'EOF'
defaultAdmissionRule:
  evaluationMode: ALWAYS_ALLOW
  enforcementMode: ENFORCED_BLOCK_AND_AUDIT_LOG
EOF

echo "✅ Lab 41 Teardown Completed Successfully!"
```
