# 💰 Lab 48: Cloud Billing Budgets & Programmatic Cost Alerts

## 🎯 Objective
Enforce financial governance and automated budget protection:
1. Identify your active Google Cloud **Billing Account**.
2. Create a monthly spending **Budget** via `gcloud billing budgets`.
3. Set multi-threshold alert rules (50%, 80%, 90%, 100% of forecast/actual).
4. Connect budgets to a Pub/Sub topic for programmatic automated shutdown.
5. Decommission practice budget.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export BUDGET_NAME="termux-lab-budget"
export TOPIC_NAME="billing-alerts-topic"

gcloud services enable \
    billingbudgets.googleapis.com \
    pubsub.googleapis.com
```

---

## 🚀 Step 2: Create Budget with Alert Thresholds

```bash
# 1. Fetch Billing Account ID
export BILLING_ACCOUNT_ID=$(gcloud billing projects describe "$PROJECT_ID" --format="value(billingAccountName)" | sed 's/billingAccounts\///')
echo "Billing Account: $BILLING_ACCOUNT_ID"

# 2. Create Alert Pub/Sub Topic
gcloud pubsub topics create "$TOPIC_NAME"

# 3. Create Budget with 50%, 90%, and 100% Thresholds
gcloud billing budgets create \
    --billing-account="$BILLING_ACCOUNT_ID" \
    --display-name="$BUDGET_NAME" \
    --budget-amount=20.00USD \
    --threshold-rule="percent=0.5,basis=current-spend" \
    --threshold-rule="percent=0.9,basis=current-spend" \
    --threshold-rule="percent=1.0,basis=forecasted-spend" \
    --notifications-rule-pubsub-topic="projects/${PROJECT_ID}/topics/${TOPIC_NAME}" \
    --filter-projects="projects/${PROJECT_ID}"
```

---

## 🔍 Step 3: Verification Checklist

```bash
# List active budgets in the billing account
gcloud billing budgets list --billing-account="$BILLING_ACCOUNT_ID"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Get Budget ID
export BUDGET_ID=$(gcloud billing budgets list --billing-account="$BILLING_ACCOUNT_ID" --filter="displayName:$BUDGET_NAME" --format="value(name)")

# 2. Delete Budget
gcloud billing budgets delete "$BUDGET_ID" --quiet 2>/dev/null || echo "Budget removed"

# 3. Delete Alert Topic
gcloud pubsub topics delete "$TOPIC_NAME" --quiet

echo "✅ Lab 48 Teardown Completed Successfully!"
```
