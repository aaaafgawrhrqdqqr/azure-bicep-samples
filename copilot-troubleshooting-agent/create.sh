#!/usr/bin/env bash
# 検証用の Ubuntu VM（B1s）を作り、SSH を自分のパブリック IP からだけ許可する
set -euo pipefail
RG=${RG:-rg-ts-demo}; LOC=${LOC:-japaneast}; VM=${VM:-vm-ts-linux}
MYIP=$(curl -s https://api.ipify.org)
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az vm create -g "$RG" -n "$VM" --image Ubuntu2204 --size Standard_B1s \
  --admin-username azureuser --generate-ssh-keys --public-ip-sku Standard \
  --nsg-rule NONE --storage-sku StandardSSD_LRS --query powerState -o tsv
az network nsg rule create -g "$RG" --nsg-name "${VM}NSG" -n AllowSSH-MyIP --priority 1000 \
  --source-address-prefixes "$MYIP" --destination-port-ranges 22 --access Allow --protocol Tcp \
  --query provisioningState -o tsv
PIP=$(az vm show -g "$RG" -n "$VM" -d --query publicIps -o tsv)
ssh -o StrictHostKeyChecking=accept-new -o ConnectTimeout=10 azureuser@"$PIP" "systemctl is-active ssh"
