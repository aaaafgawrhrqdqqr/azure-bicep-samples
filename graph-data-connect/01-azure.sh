#!/usr/bin/env bash
# ① Azure 側の入れ物を作る：ストレージ（出力先）、Data Factory（システム割り当てマネージド ID）、Key Vault（アプリの証明書を置く）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
N=${N:-$RANDOM}
STG=${STG:-stgddemo$N}; ADF=${ADF:-adf-gd-demo-$N}; KV=${KV:-kv-gd-demo-$N}
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv

# 出力先のストレージ。共有キーは使わず、Entra ID（アプリのサービス プリンシパル）で書き込む
az storage account create -g "$RG" -n "$STG" -l "$LOC" --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false --allow-shared-key-access false \
  --query "{name:name,sharedKey:allowSharedKeyAccess}" -o table
az storage container create --account-name "$STG" -n mgdc --auth-mode login --query created -o tsv 2>/dev/null \
  || { # 作った直後は自分のデータ ロールがないので、ロールを付けてから作る
    az role assignment create --assignee "$(az ad signed-in-user show --query id -o tsv)" --role "Storage Blob Data Contributor" \
      --scope "$(az storage account show -g "$RG" -n "$STG" --query id -o tsv)" --query roleDefinitionName -o tsv
    sleep 60; az storage container create --account-name "$STG" -n mgdc --auth-mode login --query created -o tsv; }

# Data Factory（拡張を入れずに ARM の REST で作る）
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.DataFactory/factories/$ADF?api-version=$ADF_API" \
  --body "{\"location\":\"$LOC\",\"identity\":{\"type\":\"SystemAssigned\"}}" --query "{name:name,state:properties.provisioningState}" -o table
ADF_MI=$(az rest --method get --url "$(ADF=$ADF adf '')" --query identity.principalId -o tsv)

# Key Vault（RBAC）。Data Factory のマネージド ID が証明書（PFX）を読めるようにする
az keyvault create -g "$RG" -n "$KV" -l "$LOC" --enable-rbac-authorization true --query "{name:name,rbac:properties.enableRbacAuthorization}" -o table
KV_ID=$(az keyvault show -n "$KV" --query id -o tsv)
az role assignment create --assignee-object-id "$ADF_MI" --assignee-principal-type ServicePrincipal \
  --role "Key Vault Secrets User" --scope "$KV_ID" --query roleDefinitionName -o tsv
az role assignment create --assignee "$(az ad signed-in-user show --query id -o tsv)" \
  --role "Key Vault Certificates Officer" --scope "$KV_ID" --query roleDefinitionName -o tsv
az role assignment create --assignee "$(az ad signed-in-user show --query id -o tsv)" \n  --role "Key Vault Secrets Officer" --scope "$KV_ID" --query roleDefinitionName -o tsv
# 05-check.sh で出力を読むため
az role assignment create --assignee "$(az ad signed-in-user show --query id -o tsv)" --role "Storage Blob Data Reader" \n  --scope "$(az storage account show -g "$RG" -n "$STG" --query id -o tsv)" --query roleDefinitionName -o tsv

printf 'STG=%s\nADF=%s\nKV=%s\n' "$STG" "$ADF" "$KV" > "$STATE"
echo "作成した：$STG / $ADF / $KV"
