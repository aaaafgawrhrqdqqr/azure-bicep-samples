#!/usr/bin/env bash
# ① rg-pb-demo に ADLS Gen2（階層型名前空間あり）のストレージ、コンテナー、Log Analytics ワークスペースを作り、
#    Blob の読み取りログ（StorageBlobLogs）をワークスペースへ送る。サインインした人に Storage Blob Data Reader を付ける
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
STG=${STG:-stpbdemo$RANDOM}
echo "STG=$STG" > .state

az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az storage account create -g "$RG" -n "$STG" -l "$LOC" --sku Standard_LRS --kind StorageV2 \
  --hns true --access-tier Hot --min-tls-version TLS1_2 --allow-blob-public-access false \
  --query provisioningState -o tsv
STG_ID=$(az storage account show -g "$RG" -n "$STG" --query id -o tsv)

# データの読み書きは Entra ID（RBAC）で行う。Power BI の ADLS Gen2 コネクタは ACL ではなく RBAC が必要
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User \
  --role "Storage Blob Data Reader" --scope "$STG_ID" --query roleDefinitionName -o tsv
# コンテナーは ARM（管理プレーン）で作る。データの読み取り権限だけで済むように
az storage container-rm create -g "$RG" --storage-account "$STG" -n "$CONTAINER" --query name -o tsv

az monitor log-analytics workspace create -g "$RG" -n "$LAW" -l "$LOC" --retention-time 30 \
  --query provisioningState -o tsv
LAW_ID=$(az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query id -o tsv)
az monitor diagnostic-settings create -n to-law --resource "$STG_ID/blobServices/default" \
  --workspace "$LAW_ID" --export-to-resource-specific true \
  --logs '[{"category":"StorageRead","enabled":true},{"category":"StorageWrite","enabled":true}]' \
  --query name -o tsv
echo "作成: $RG / $STG / $LAW"
