# 🌐 Lab 20: Cloud DNS Managed Zones & Record Sets

## 🎯 Objective
Master private and public DNS management with Google Cloud DNS:
1. Create a **Private Managed DNS Zone** bound to a VPC network.
2. Manage DNS Record Sets using atomic **DNS Transactions** (A, CNAME, TXT records).
3. Query DNS records via `gcloud dns record-sets list`.
4. Clean up records and delete the DNS zone.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export ZONE_NAME="internal-corp-zone"
export DOMAIN_NAME="internal.company.local."

gcloud services enable dns.googleapis.com
```

---

## 🚀 Step 2: Create Private DNS Managed Zone

```bash
gcloud dns managed-zones create "$ZONE_NAME" \
    --dns-name="$DOMAIN_NAME" \
    --description="Private DNS zone for internal services" \
    --visibility="private" \
    --networks="default"
```

---

## 📝 Step 3: Atomic DNS Record Updates via Transactions

### 1. Start DNS Transaction
```bash
gcloud dns record-sets transaction start --zone="$ZONE_NAME"
```

### 2. Add 'A' Record for Database
```bash
gcloud dns record-sets transaction add "10.0.1.50" \
    --name="db.${DOMAIN_NAME}" \
    --ttl=300 \
    --type="A" \
    --zone="$ZONE_NAME"
```

### 3. Add 'CNAME' Record for Web App
```bash
gcloud dns record-sets transaction add "db.${DOMAIN_NAME}" \
    --name="postgres.${DOMAIN_NAME}" \
    --ttl=300 \
    --type="CNAME" \
    --zone="$ZONE_NAME"
```

### 4. Add 'TXT' Verification Record
```bash
gcloud dns record-sets transaction add '"v=spf1 include:_spf.google.com ~all"' \
    --name="${DOMAIN_NAME}" \
    --ttl=300 \
    --type="TXT" \
    --zone="$ZONE_NAME"
```

### 5. Execute & Commit Transaction
```bash
gcloud dns record-sets transaction execute --zone="$ZONE_NAME"
```

---

## 🔍 Step 4: Verification Checklist

```bash
# List all record sets inside the managed zone
gcloud dns record-sets list --zone="$ZONE_NAME"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

```bash
# 1. Delete custom records (retaining default NS and SOA)
gcloud dns record-sets delete "postgres.${DOMAIN_NAME}" --type="CNAME" --zone="$ZONE_NAME" --quiet
gcloud dns record-sets delete "db.${DOMAIN_NAME}" --type="A" --zone="$ZONE_NAME" --quiet
gcloud dns record-sets delete "${DOMAIN_NAME}" --type="TXT" --zone="$ZONE_NAME" --quiet

# 2. Delete Managed Zone
gcloud dns managed-zones delete "$ZONE_NAME" --quiet

# 3. Clean up transaction artifacts if any
rm -f transaction.yaml

echo "✅ Lab 20 Teardown Completed Successfully!"
```
