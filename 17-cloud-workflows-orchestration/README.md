# 🔀 Lab 17: Cloud Workflows (Serverless Microservice Orchestration)

## 🎯 Objective
Learn serverless workflow orchestration with Google Cloud Workflows:
1. Author a multi-step Workflow definition in YAML with conditional branching and external HTTP calls.
2. Deploy the Workflow via `gcloud workflows`.
3. Execute the Workflow with JSON arguments directly from Termux.
4. Retrieve and inspect execution state and output.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export WORKFLOW_NAME="order-processing-workflow"

gcloud services enable workflows.googleapis.com
```

---

## 📜 Step 2: Define Workflow in YAML

Create a workflow that fetches random data, checks an order amount condition, and returns a structured response:

```bash
cat << 'EOF' > workflow.yaml
main:
  params: [args]
  steps:
    - init:
        assign:
          - orderId: ${args.orderId}
          - amount: ${args.amount}
    - checkThreshold:
        switch:
          - condition: ${amount > 100}
            next: highValueProcessing
        next: standardProcessing
    - highValueProcessing:
        return:
          status: "APPROVED_HIGH_VALUE"
          orderId: ${orderId}
          discount: "15%"
    - standardProcessing:
        return:
          status: "APPROVED_STANDARD"
          orderId: ${orderId}
          discount: "5%"
EOF
```

---

## 🚀 Step 3: Deploy & Execute Workflow

### 1. Deploy Workflow
```bash
gcloud workflows deploy "$WORKFLOW_NAME" \
    --source=workflow.yaml \
    --location="$REGION" \
    --description="Order decision engine"

rm -f workflow.yaml
```

### 2. Execute Workflow with JSON Input
```bash
# Execute for High Value order
gcloud workflows run "$WORKFLOW_NAME" \
    --location="$REGION" \
    --data='{"orderId": "ORD-9901", "amount": 250}'
```

---

## 🔍 Step 4: Verification & Execution History

```bash
# List recent executions
gcloud workflows executions list "$WORKFLOW_NAME" --location="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete the workflow
gcloud workflows delete "$WORKFLOW_NAME" --location="$REGION" --quiet

echo "✅ Lab 17 Teardown Completed Successfully!"
```
