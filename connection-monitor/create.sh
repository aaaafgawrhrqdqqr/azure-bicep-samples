#!/usr/bin/env bash
# ① VNet・NSG・VM 2 台（B1s、パブリック IP なし）・Log Analytics ワークスペースを作り、
#    VM に Network Watcher 拡張機能を入れる
set -e; . ./env.sh
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az network nsg create -g "$RG" -n "$NSG" --query NewNSG.provisioningState -o tsv
az network vnet create -g "$RG" -n vnet-cn-demo --address-prefixes 10.40.0.0/16 \
  --subnet-name snet-vm --subnet-prefixes 10.40.1.0/24 --query newVNet.provisioningState -o tsv
# 新しいサブネットは既定の送信アクセスが無効なので、外（www.microsoft.com）へのテスト用に有効にする
az network vnet subnet update -g "$RG" --vnet-name vnet-cn-demo -n snet-vm \
  --network-security-group "$NSG" --default-outbound-access true --query provisioningState -o tsv
az monitor log-analytics workspace create -g "$RG" -n "$LAW" --query provisioningState -o tsv
for v in vm-cn-a vm-cn-b; do
  az vm create -g "$RG" -n $v --image Ubuntu2404 --size Standard_B1s \
    --vnet-name vnet-cn-demo --subnet snet-vm --public-ip-address "" --nsg "" \
    --storage-sku Standard_LRS --admin-username azureuser --generate-ssh-keys \
    --query "{vm:id,ip:privateIpAddress}" -o tsv
done
# 接続モニターのソースになる VM には Network Watcher 拡張機能が要る（宛先の VM は不要。今回は両方に入れる）
for v in vm-cn-a vm-cn-b; do
  az vm extension set -g "$RG" --vm-name $v --publisher Microsoft.Azure.NetworkWatcher \
    --name NetworkWatcherAgentLinux --query provisioningState -o tsv
done
