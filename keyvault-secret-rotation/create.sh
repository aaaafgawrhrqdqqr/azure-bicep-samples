#!/usr/bin/env bash
# ① Key Vault（RBAC）、ローテーションするストレージ、Flex 従量課金の関数アプリ（システム割り当てマネージド ID）を作り、ロールを付ける
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
S=${S:-$RANDOM}
KV=kv-kr-demo-$S; ST=stkrtarget$S; FST=stkrfunc$S; FUNC=func-kr-demo-$S
printf 'KV=%s\nST=%s\nFST=%s\nFUNC=%s\n' "$KV" "$ST" "$FST" "$FUNC" > "$STATE"

for ns in Microsoft.KeyVault Microsoft.EventGrid Microsoft.Web; do az provider register -n $ns --wait; done
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az keyvault create -n "$KV" -g "$RG" -l "$LOC" --enable-rbac-authorization true --retention-days 7 --query name -o tsv
az storage account create -n "$ST" -g "$RG" -l "$LOC" --sku Standard_LRS --min-tls-version TLS1_2 --allow-blob-public-access false --query name -o tsv
az storage account create -n "$FST" -g "$RG" -l "$LOC" --sku Standard_LRS --min-tls-version TLS1_2 --allow-blob-public-access false --query name -o tsv
az functionapp create -n "$FUNC" -g "$RG" --storage-account "$FST" --flexconsumption-location "$LOC" \
  --runtime python --runtime-version 3.12 --instance-memory 512 --assign-identity '[system]' --query state -o tsv

MI=$(az functionapp identity show -n "$FUNC" -g "$RG" --query principalId -o tsv)
KV_ID=$(az keyvault show -n "$KV" --query id -o tsv)
ST_ID=$(az storage account show -n "$ST" -g "$RG" --query id -o tsv)
ME=$(az ad signed-in-user show --query id -o tsv)
# 関数：シークレットの読み書き（Key Vault）と、アクセス キーの再生成（ローテーションする側のストレージだけ）
az role assignment create --assignee-object-id "$MI" --assignee-principal-type ServicePrincipal --role "Key Vault Secrets Officer" --scope "$KV_ID" --query roleDefinitionName -o tsv
az role assignment create --assignee-object-id "$MI" --assignee-principal-type ServicePrincipal --role "Storage Account Key Operator Service Role" --scope "$ST_ID" --query roleDefinitionName -o tsv
# 自分：最初のシークレットを入れるため
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User --role "Key Vault Secrets Officer" --scope "$KV_ID" --query roleDefinitionName -o tsv
cat "$STATE"
