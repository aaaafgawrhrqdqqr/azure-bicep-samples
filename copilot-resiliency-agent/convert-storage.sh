#!/bin/bash
# ストレージ アカウントを LRS から ZRS に変換する（公式の顧客主導の変換）
# エージェントが生成した CLI は、新しい ZRS のアカウントを作る内容だった。データを残したまま変えるのはこちら
RG=${RG:-rg-rs-demo}
SA=${SA:?ストレージ アカウント名を SA に入れる}
az storage account migration start --account-name "$SA" -g "$RG" --sku Standard_ZRS --no-wait --yes
sleep 30
az storage account migration show --account-name "$SA" -g "$RG" --migration-name default \
  --query "{status:migrationStatus,target:targetSkuName}" -o tsv
az storage account show -n "$SA" -g "$RG" --query sku.name -o tsv