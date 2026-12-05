#!/usr/bin/env bash
# ① VNet 2 つ（ピアリング）・NSG・VM 2 台（B1s、パブリック IP なし）を作る
set -e; . ./env.sh
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
# vm-vnm-b のサブネットの NSG：vnet-vnm-a からの TCP 80 を明示的に許可（優先度 200。検証で 150 の拒否を足す）
az network nsg create -g "$RG" -n "$NSG" --query NewNSG.provisioningState -o tsv
az network nsg rule create -g "$RG" --nsg-name "$NSG" -n allow-80-from-a --priority 200 \
  --direction Inbound --access Allow --protocol Tcp --source-address-prefixes 10.51.0.0/16 \
  --destination-port-ranges 80 --query provisioningState -o tsv
az network vnet create -g "$RG" -n vnet-vnm-a --address-prefixes 10.51.0.0/16 \
  --subnet-name snet-vm --subnet-prefixes 10.51.1.0/24 --query newVNet.provisioningState -o tsv
az network vnet create -g "$RG" -n vnet-vnm-b --address-prefixes 10.52.0.0/16 \
  --subnet-name snet-vm --subnet-prefixes 10.52.1.0/24 --query newVNet.provisioningState -o tsv
# 実行コマンドの拡張機能を確実に動かすため、既定の送信アクセスを有効にしておく
az network vnet subnet update -g "$RG" --vnet-name vnet-vnm-a -n snet-vm \
  --default-outbound-access true --query provisioningState -o tsv
az network vnet subnet update -g "$RG" --vnet-name vnet-vnm-b -n snet-vm \
  --network-security-group "$NSG" --default-outbound-access true --query provisioningState -o tsv
az network vnet peering create -g "$RG" -n a-to-b --vnet-name vnet-vnm-a --remote-vnet vnet-vnm-b \
  --allow-vnet-access --query provisioningState -o tsv
az network vnet peering create -g "$RG" -n b-to-a --vnet-name vnet-vnm-b --remote-vnet vnet-vnm-a \
  --allow-vnet-access --query provisioningState -o tsv
az vm create -g "$RG" -n vm-vnm-a --image Ubuntu2404 --size Standard_B1s \
  --vnet-name vnet-vnm-a --subnet snet-vm --public-ip-address "" --nsg "" \
  --storage-sku Standard_LRS --admin-username azureuser --generate-ssh-keys \
  --query privateIpAddress -o tsv
az vm create -g "$RG" -n vm-vnm-b --image Ubuntu2404 --size Standard_B1s \
  --vnet-name vnet-vnm-b --subnet snet-vm --public-ip-address "" --nsg "" \
  --storage-sku Standard_LRS --admin-username azureuser --generate-ssh-keys \
  --custom-data cloud-init.yaml --query privateIpAddress -o tsv
