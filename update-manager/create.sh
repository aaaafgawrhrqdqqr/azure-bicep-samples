#!/bin/bash
# 検証用の Windows と Linux の VM を 1 台ずつ作る（東日本、パブリック IP なし）
# Windows の管理者パスワードは環境変数 ADMIN_PASSWORD で渡す（ログインはしない）
set -e
RG=rg-um-demo
LOC=japaneast

az group create -n $RG -l $LOC -o none

# 更新プログラムを取りに行くため、送信の既定のアクセスを有効にしたサブネット
az network vnet create -g $RG -n vnet-um --address-prefixes 10.70.0.0/16 -o none
az network vnet subnet create -g $RG --vnet-name vnet-um -n snet-vm \
  --address-prefixes 10.70.1.0/24 --default-outbound-access true -o none

# Windows Server 2022 Azure Edition（パッチ オーケストレーションは既定のまま）
az vm create -g $RG -n vm-um-win \
  --image MicrosoftWindowsServer:WindowsServer:2022-datacenter-azure-edition:latest \
  --size Standard_B2s --storage-sku StandardSSD_LRS \
  --vnet-name vnet-um --subnet snet-vm --public-ip-address "" --nsg "" \
  --admin-username azureuser --admin-password "$ADMIN_PASSWORD" -o none

# Ubuntu 22.04（パッチ オーケストレーションは既定のまま）
az vm create -g $RG -n vm-um-lnx \
  --image Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest \
  --size Standard_B1s --storage-sku StandardSSD_LRS \
  --vnet-name vnet-um --subnet snet-vm --public-ip-address "" --nsg "" \
  --admin-username azureuser --generate-ssh-keys -o none

az vm list -g $RG --query "[].{name:name, win:osProfile.windowsConfiguration.patchSettings, lnx:osProfile.linuxConfiguration.patchSettings}" -o json
