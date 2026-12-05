#!/bin/bash
# 割り当てのあとに、定期評価を指定せずに Linux VM を作り、assessmentMode を確かめる
set -e
export MSYS_NO_PATHCONV=1  # Git Bash でパスが変換されないように
RG=rg-um-demo
date -u +%H:%M:%SZ
az vm create -g $RG -n vm-um-new \
  --image Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest \
  --size Standard_B1s --storage-sku StandardSSD_LRS \
  --vnet-name vnet-um --subnet snet-vm --public-ip-address "" --nsg "" \
  --admin-username azureuser --generate-ssh-keys -o none
date -u +%H:%M:%SZ
az vm show -g $RG -n vm-um-new --query "osProfile.linuxConfiguration.patchSettings" -o json
