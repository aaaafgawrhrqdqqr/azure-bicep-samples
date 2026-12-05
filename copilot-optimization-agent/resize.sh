#!/bin/bash
# 最適化エージェントが生成した Azure CLI のスクリプトと同じ手順（変数だけ環境変数にした）
# サイズの確認 → 割り当て解除 → サイズ変更 → 起動
set -e
resourceGroup=${RG:-rg-op-demo}
vmName=${VM:-vm-op-app01}
newSize=${SIZE:-Standard_B1s}

# 1) 利用可能なサイズを確認
az vm list-vm-resize-options --resource-group "$resourceGroup" --name "$vmName" --query "[?name=='$newSize'].name" -o tsv

# 2) VM を停止（deallocate）
time az vm deallocate --resource-group "$resourceGroup" --name "$vmName" -o none

# 3) VM をリサイズ
time az vm resize --resource-group "$resourceGroup" --name "$vmName" --size "$newSize" --query hardwareProfile.vmSize -o tsv

# 4) VM を起動
time az vm start --resource-group "$resourceGroup" --name "$vmName" -o none

az vm show -g "$resourceGroup" -n "$vmName" -d --query "{size:hardwareProfile.vmSize,power:powerState}" -o tsv