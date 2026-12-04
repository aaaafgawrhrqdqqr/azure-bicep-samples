#!/usr/bin/env bash
# ① リソース グループとストレージ アカウント（Standard LRS）を作る
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
STG=${STG:-stchdemo$RANDOM}
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az storage account create -g "$RG" -n "$STG" -l "$LOC" --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false \
  --query "{name:name,tls:minimumTlsVersion,publicAccess:allowBlobPublicAccess}" -o table
echo "STG=$STG" > "$STATE"
echo "作成した時刻（UTC）: $(date -u +%FT%TZ)"
