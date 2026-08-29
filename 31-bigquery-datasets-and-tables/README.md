# 📊 Lab 31: BigQuery Datasets, Partitioned Tables & Queries

## 🎯 Objective
Master data warehousing operations using Google BigQuery CLI (`bq` / `gcloud`):
1. Create a **BigQuery Dataset** with default table expiration.
2. Create **Time-Partitioned** and **Clustered Tables** for query performance and cost optimization.
3. Ingest local CSV data from Termux directly into BigQuery.
4. Execute SQL queries and export query results.
5. Decommission dataset and tables.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export LOCATION="US"
export DATASET_NAME="ecommerce_analytics"
export TABLE_NAME="daily_sales"

gcloud services enable bigquery.googleapis.com
```

---

## 🚀 Step 2: Create Dataset & Partitioned Table

### 1. Create Dataset
```bash
bq --location="$LOCATION" mk \
    --dataset \
    --description="Ecommerce analytics practice dataset" \
    "${PROJECT_ID}:${DATASET_NAME}"
```

### 2. Create Partitioned & Clustered Table Schema
Create a table partitioned by `sale_date` (DAY) and clustered by `category`:
```bash
bq mk \
    --table \
    --time_partitioning_field="sale_date" \
    --time_partitioning_type="DAY" \
    --clustering_fields="category,store_id" \
    "${PROJECT_ID}:${DATASET_NAME}.${TABLE_NAME}" \
    "sale_date:DATE,order_id:STRING,category:STRING,store_id:STRING,amount:FLOAT,items_count:INTEGER"
```

---

## 📥 Step 3: Load Data & Query via CLI

### 1. Create Sample CSV Data
```bash
cat << 'EOF' > sales.csv
2026-08-25,ord_101,Electronics,store_east,299.99,1
2026-08-25,ord_102,Clothing,store_west,45.50,3
2026-08-26,ord_103,Electronics,store_north,1200.00,2
2026-08-26,ord_104,Groceries,store_east,78.20,6
EOF

# Load CSV into BigQuery table
bq load \
    --source_format=CSV \
    --skip_leading_rows=0 \
    "${PROJECT_ID}:${DATASET_NAME}.${TABLE_NAME}" \
    sales.csv

rm -f sales.csv
```

### 2. Execute SQL Query
```bash
bq query \
    --nouse_legacy_sql \
    --format=pretty \
    "SELECT category, SUM(amount) AS total_revenue, SUM(items_count) AS total_items 
     FROM \`${PROJECT_ID}.${DATASET_NAME}.${TABLE_NAME}\` 
     GROUP BY category 
     ORDER BY total_revenue DESC"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# Delete dataset and all contained tables recursively
bq rm -r -f -d "${PROJECT_ID}:${DATASET_NAME}"

echo "✅ Lab 31 Teardown Completed Successfully!"
```
