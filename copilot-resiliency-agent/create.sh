#!/bin/bash
# ゾーン冗長でない安いリソースを作る（回復性エージェントの題材）
set -e
RG=${RG:-rg-rs-demo}
LOC=${LOC:-japaneast}
SA=${SA:-strsdemo$RANDOM}
az group create -n "$RG" -l "$LOC" -o none
# ゾーンを指定しない B1s の VM（パブリック IP なし）
az vm create -g "$RG" -n vm-rs-web01 --image Ubuntu2404 --size Standard_B1s \
  --admin-username azureuser --generate-ssh-keys \
  --public-ip-address "" --nsg "" --storage-sku StandardSSD_LRS --query powerState -o tsv
az vm deallocate -g "$RG" -n vm-rs-web01 --no-wait
# LRS のストレージ アカウント
az storage account create -g "$RG" -n "$SA" -l "$LOC" --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false --query "{name:name,sku:sku.name}" -o tsv
echo "リソース グループの ID（エージェントに渡す）:"
az group show -n "$RG" --query id -o tsv