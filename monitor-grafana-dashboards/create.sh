#!/usr/bin/env bash
# ① 見る対象のストレージと、そのログを受ける Log Analytics ワークスペースを作る（Grafana 側に作るものはない）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
S=${S:-$RANDOM}
LAW=law-amd-demo-$S; ST=stamddemo$S
printf 'LAW=%s\nST=%s\n' "$LAW" "$ST" > "$STATE"
EXP=$(date -u -d '+4 hours' +%Y-%m-%dT%H:%MZ)   # 消し忘れ対策のタグ（作成から 4 時間後）

for ns in Microsoft.Dashboard Microsoft.OperationalInsights Microsoft.Storage; do az provider register -n $ns --wait; done
az group create -n "$RG" -l "$LOC" --tags purpose=blog owner=amd expires="$EXP" --query properties.provisioningState -o tsv
az monitor log-analytics workspace create -n "$LAW" -g "$RG" -l "$LOC" --retention-time 30 --query provisioningState -o tsv
az storage account create -n "$ST" -g "$RG" -l "$LOC" --sku Standard_LRS --min-tls-version TLS1_2 \
  --allow-blob-public-access false --allow-shared-key-access false --query provisioningState -o tsv
LAW_ID=$(az monitor log-analytics workspace show -n "$LAW" -g "$RG" --query id -o tsv)
ST_ID=$(az storage account show -n "$ST" -g "$RG" --query id -o tsv)
az monitor diagnostic-settings create -n to-law --resource "$ST_ID/blobServices/default" --workspace "$LAW_ID" \
  --logs '[{"categoryGroup":"allLogs","enabled":true}]' --query name -o tsv
# 自分：traffic.sh で Blob を読み書きするため（共有キーは無効にしている）
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User --role "Storage Blob Data Contributor" --scope "$ST_ID" --query roleDefinitionName -o tsv
cat "$STATE"
