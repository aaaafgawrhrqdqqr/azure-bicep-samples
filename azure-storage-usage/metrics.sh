#!/usr/bin/env bash
# 容量メトリックを確かめる（アカウント全体とコンテナー別）
export MSYS_NO_PATHCONV=1
SA=${SA_NAME:?SA_NAME を設定してください}
ID=$(az storage account show -g rg-stusage-demo -n $SA --query id -o tsv)

# コンテナー別の容量（高度なプラットフォーム メトリック）を有効にする
az storage advanced-platform-metric create -g rg-stusage-demo --account-name $SA --enabled --rule-config-filter-type AllContainersFilter -o none

# アカウント全体
az monitor metrics list --resource $ID --metric UsedCapacity --interval PT1H -o table
az monitor metrics list --resource $ID/blobServices/default --metric BlobCapacity --interval PT1H -o table
# コンテナー別（反映まで最大 6 時間）
az monitor metrics list --resource $ID --metric ContainerUsedSize --dimension ContainerName --interval PT1H -o table
