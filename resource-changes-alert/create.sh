#!/usr/bin/env bash
# ① ストレージ アカウント、NSG、Log Analytics ワークスペースを作る
set -e; . ./env.sh
STG=${STG:-strcdemo$RANDOM}
echo "STG=$STG" > "$STATE"
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az storage account create -g "$RG" -n "$STG" -l "$LOC" --sku Standard_LRS --kind StorageV2 \
  --allow-blob-public-access false --min-tls-version TLS1_2 --query provisioningState -o tsv
az network nsg create -g "$RG" -n nsg-rc-demo -l "$LOC" --query NewNSG.provisioningState -o tsv
az monitor log-analytics workspace create -g "$RG" -n law-rc-demo -l "$LOC" --query provisioningState -o tsv
