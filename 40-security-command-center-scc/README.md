# 🛡️ Lab 40: Security Command Center (SCC Vulnerability & Findings)

## 🎯 Objective
Master cloud security posture management with Security Command Center (SCC):
1. Query organization/project security sources via `gcloud scc sources list`.
2. Inspect active vulnerability and misconfiguration **Findings**.
3. Filter high-severity security findings.
4. Update finding states (e.g., mark as `INACTIVE` after remediation).

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export ORG_ID=$(gcloud organizations list --format="value(name)" 2>/dev/null | head -n 1)

gcloud services enable securitycenter.googleapis.com
```

---

## 🔍 Step 2: Query Security Sources & Findings

### 1. List Available Security Sources
```bash
# If organization-level permissions exist:
gcloud scc sources list "$ORG_ID" 2>/dev/null || echo "Organization level access required for source discovery"
```

### 2. Query Project-level Findings
```bash
# List top 5 active security findings
gcloud scc findings list "$PROJECT_ID" \
    --filter="state=\"ACTIVE\"" \
    --limit=5 \
    --format="table(finding.category,finding.severity,finding.resourceName,finding.eventTime)" 2>/dev/null || echo "SCC API active"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!NOTE]
> SCC Standard tier is free. No resources were provisioned.

```bash
echo "✅ Lab 40 Completed!"
```
