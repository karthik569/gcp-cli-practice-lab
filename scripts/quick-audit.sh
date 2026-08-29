#!/usr/bin/env bash
# Quick Audit Script to detect running / billable resources across all 50 GCP services before closing Termux

PROJECT_ID=$(gcloud config get-value project 2>/dev/null)

if [ -z "$PROJECT_ID" ]; then
    echo "❌ No active GCP project configured in gcloud. Run: gcloud config set project <PROJECT_ID>"
    exit 1
fi

echo "============================================================"
echo "🔍 AUDITING ACTIVE GCP RESOURCES IN PROJECT: $PROJECT_ID"
echo "============================================================"

echo ""
echo "🖥️  [Compute Engine Instances & MIGs]"
gcloud compute instances list --format="table(name,zone,machineType,status)" 2>/dev/null || true
gcloud compute instance-groups managed list --format="table(name,zone,baseInstanceName,size)" 2>/dev/null || true

echo ""
echo "💾 [Compute Engine Disks & Snapshots]"
gcloud compute disks list --format="table(name,zone,sizeGb,status,type)" 2>/dev/null || true
gcloud compute snapshots list --format="table(name,diskSizeGb,status)" 2>/dev/null || true

echo ""
echo "🌐 [Load Balancers & Forwarding Rules]"
gcloud compute forwarding-rules list --format="table(name,region,IPAddress,target)" 2>/dev/null || true

echo ""
echo "🌐 [VPC Cloud NAT Routers & VPN Gateways]"
gcloud compute routers list --format="table(name,region,network)" 2>/dev/null || true
gcloud compute vpn-gateways list --format="table(name,region,network)" 2>/dev/null || true

echo ""
echo "☸️  [Google Kubernetes Engine (GKE) Clusters]"
gcloud container clusters list --format="table(name,location,status,currentNodeCount)" 2>/dev/null || true

echo ""
echo "🗄️  [Cloud SQL & AlloyDB Instances]"
gcloud sql instances list --format="table(name,databaseVersion,region,tier,state)" 2>/dev/null || true
gcloud alloydb instances list --region="-" --format="table(name,cluster,state)" 2>/dev/null || true

echo ""
echo "⚡ [Cloud Spanner & Bigtable Instances]"
gcloud spanner instances list --format="table(name,config,state)" 2>/dev/null || true
gcloud bigtable instances list --format="table(NAME,DISPLAY_NAME,STATE)" 2>/dev/null || true

echo ""
echo "⚡ [Cloud Memorystore Redis & Filestore NFS]"
gcloud redis instances list --region="-" --format="table(name,region,tier,memorySizeGb)" 2>/dev/null || true
gcloud filestore instances list --format="table(name,tier,state)" 2>/dev/null || true

echo ""
echo "⚡ [Serverless: Cloud Run, Functions & API Gateway]"
gcloud run services list --format="table(metadata.name,region,status.url)" 2>/dev/null || true
gcloud functions list --format="table(name,state,environment)" 2>/dev/null || true
gcloud api-gateway gateways list --format="table(name,state,defaultHostname)" 2>/dev/null || true

echo ""
echo "📦 [Cloud Storage Buckets & Artifact Repositories]"
gcloud storage buckets list --format="table(name,location,storageClass)" 2>/dev/null || true
gcloud artifacts repositories list --format="table(name,format,location)" 2>/dev/null || true

echo ""
echo "⚙️  [Cloud Tasks Queues & Cloud Scheduler Cron Jobs]"
gcloud tasks queues list --format="table(name,state)" 2>/dev/null || true
gcloud scheduler jobs list --format="table(name,schedule,state)" 2>/dev/null || true

echo ""
echo "============================================================"
echo "✅ Audit completed. If you see unused resources above, run the teardown commands from the corresponding lab!"
echo "============================================================"
