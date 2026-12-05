#!/usr/bin/env bash
# ① Log Analytics ワークスペース、見る対象のストレージ（診断設定でログを送る）、Azure Managed Grafana（Standard X1）を作る
#    ロールは自分で付ける：Grafana の ID に「監視閲覧者」をリソース グループだけ、自分に「Grafana 管理者」をワークスペースだけ
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
S=${S:-$RANDOM}
LAW=law-gf-demo-$S; ST=stgfdemo$S; GF=gf-demo-$S
printf 'LAW=%s\nST=%s\nGF=%s\n' "$LAW" "$ST" "$GF" > "$STATE"

for ns in Microsoft.Dashboard Microsoft.OperationalInsights Microsoft.Storage; do az provider register -n $ns --wait; done
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az monitor log-analytics workspace create -n "$LAW" -g "$RG" -l "$LOC" --retention-time 30 --query provisioningState -o tsv
az storage account create -n "$ST" -g "$RG" -l "$LOC" --sku Standard_LRS --min-tls-version TLS1_2 \
  --allow-blob-public-access false --allow-shared-key-access false --query provisioningState -o tsv
LAW_ID=$(az monitor log-analytics workspace show -n "$LAW" -g "$RG" --query id -o tsv)
ST_ID=$(az storage account show -n "$ST" -g "$RG" --query id -o tsv)
az monitor diagnostic-settings create -n to-law --resource "$ST_ID/blobServices/default" --workspace "$LAW_ID" \
  --logs '[{"categoryGroup":"allLogs","enabled":true}]' --query name -o tsv

# Grafana：既定（Standard、X1）。既定のロールの割り当て（サブスクリプション全体の監視閲覧者）は作らない
az grafana create -n "$GF" -g "$RG" -l "$LOC" --sku-tier Standard --skip-role-assignments true \
  --query "{state:properties.provisioningState, sku:sku.name, version:properties.grafanaMajorVersion, endpoint:properties.endpoint}" -o tsv
GF_ID=$(az grafana show -n "$GF" -g "$RG" --query id -o tsv)
MI=$(az grafana show -n "$GF" -g "$RG" --query identity.principalId -o tsv)
ME=$(az ad signed-in-user show --query id -o tsv)
RG_ID=$(az group show -n "$RG" --query id -o tsv)
az role assignment create --assignee-object-id "$MI" --assignee-principal-type ServicePrincipal --role "Monitoring Reader" --scope "$RG_ID" --query roleDefinitionName -o tsv
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User --role "Grafana Admin" --scope "$GF_ID" --query roleDefinitionName -o tsv
# 自分：traffic.sh で Blob を読み書きするため（共有キーは無効にしている）
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User --role "Storage Blob Data Contributor" --scope "$ST_ID" --query roleDefinitionName -o tsv
cat "$STATE"
