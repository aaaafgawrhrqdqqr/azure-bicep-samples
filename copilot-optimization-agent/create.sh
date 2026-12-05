#!/bin/bash
# 検証用の VM を 1 台作る（ほとんど使わない VM として、最適化エージェントに聞く題材にする）
set -e
RG=${RG:-rg-op-demo}
LOC=${LOC:-japaneast}
VM=${VM:-vm-op-app01}
az group create -n "$RG" -l "$LOC" -o none
az vm create -g "$RG" -n "$VM" --image Ubuntu2404 --size Standard_B2s \
  --admin-username azureuser --generate-ssh-keys \
  --public-ip-address "" --nsg "" --storage-sku StandardSSD_LRS \
  --query "{state:powerState}" -o tsv
# この時点の Advisor のコスト推奨（作った当日は 0 件）
az advisor recommendation list --category Cost --query "length(@)" -o tsv
# 最適化エージェントに渡す ARM リソース URI
az vm show -g "$RG" -n "$VM" --query id -o tsv