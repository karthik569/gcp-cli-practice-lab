# 🌐 Lab 49: Cloud HA-VPN & Network Connectivity

## 🎯 Objective
Master enterprise hybrid-cloud connectivity using Cloud High Availability (HA) VPN:
1. Create a Cloud Router configured with BGP ASN.
2. Provision a multi-interface **HA-VPN Gateway** (`gcloud compute vpn-gateways`).
3. Retrieve public VPN gateway interface IPs.
4. Clean up VPN gateways and routers immediately.

---

## 🛠️ Step 1: Set Variables & Enable APIs

```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION="us-central1"
export ROUTER_NAME="vpn-bgp-router"
export VPN_GW_NAME="enterprise-ha-vpn"

gcloud services enable compute.googleapis.com
```

---

## 🚀 Step 2: Create Cloud Router & HA-VPN Gateway

### 1. Create BGP Cloud Router
```bash
gcloud compute routers create "$ROUTER_NAME" \
    --network="default" \
    --region="$REGION" \
    --asn=65001
```

### 2. Create HA-VPN Gateway (2 High Availability Interfaces)
```bash
gcloud compute vpn-gateways create "$VPN_GW_NAME" \
    --network="default" \
    --region="$REGION"
```

---

## 🔍 Step 3: Verification Checklist

```bash
# 1. Inspect HA-VPN Gateway interfaces and allocated public IP endpoints
gcloud compute vpn-gateways describe "$VPN_GW_NAME" --region="$REGION" --format="json(name,vpnInterfaces)"

# 2. List VPN gateways
gcloud compute vpn-gateways list --region="$REGION"
```

---

## 🧹 Teardown & Cleanup (Zero-Cost Guarantee)

> [!WARNING]
> HA-VPN Gateways incur an hourly charge per interface. Delete immediately after testing:

```bash
# 1. Delete HA-VPN Gateway
gcloud compute vpn-gateways delete "$VPN_GW_NAME" --region="$REGION" --quiet

# 2. Delete Cloud Router
gcloud compute routers delete "$ROUTER_NAME" --region="$REGION" --quiet

echo "✅ Lab 49 Teardown Completed Successfully!"
```
