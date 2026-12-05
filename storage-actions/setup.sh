#!/usr/bin/env bash
# リソース グループ・ストレージ アカウント・イベントを受けるキューを作る（東日本）
set -euo pipefail
RG=${RG:-rg-sa-demo}; LOC=japaneast; SA=${SA:-sademo$RANDOM}
az extension add --name storage-actions --only-show-errors
az provider register -n Microsoft.StorageActions
az group create -n "$RG" -l "$LOC" -o none
az storage account create -g "$RG" -n "$SA" -l "$LOC" --sku Standard_LRS --kind StorageV2 \
  --access-tier Hot --min-tls-version TLS1_2 --allow-blob-public-access false -o none
ID=$(az storage account show -g "$RG" -n "$SA" --query id -o tsv)
KEY=$(az storage account keys list -g "$RG" -n "$SA" --query "[0].value" -o tsv)
az storage queue create -n sa-events --account-name "$SA" --account-key "$KEY" -o none
# 割り当ての「キューに登録」「完了」のイベントをキューに送る
az eventgrid event-subscription create --name sa-task-events --source-resource-id "$ID" \
  --endpoint-type storagequeue --endpoint "$ID/queueServices/default/queues/sa-events" \
  --included-event-types Microsoft.Storage.StorageTaskAssignmentQueued Microsoft.Storage.StorageTaskAssignmentCompleted -o none
echo "SA=$SA"
