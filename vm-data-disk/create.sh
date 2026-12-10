#!/bin/bash
# 検証用の RG と Linux VM（Ubuntu 24.04、Standard_B1s、パブリック IP なし）を作る
RG=rg-ddisk-demo
az group create -n $RG -l japaneast --tags expires=$(date -d '+1 day' +%Y-%m-%d) -o none
az vm create -g $RG -n vm-ddisk-01 --image Ubuntu2404 --size Standard_B1s \
  --admin-username azureuser --generate-ssh-keys --public-ip-address "" --nsg "" \
  --storage-sku StandardSSD_LRS --os-disk-delete-option Delete --nic-delete-option Delete -o none
