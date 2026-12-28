#!/usr/bin/env bash
# 名前の変更を試す（create.ps1 のあとに実行）。Git Bash では MSYS_NO_PATHCONV=1 を付ける
set -u
rg=rg-rename-demo

# 1. --set name で書き換える（エラーにならず、名前は変わらない）
az group update -n $rg --set name=rg-renamed-demo --query name -o tsv
az resource update -g $rg -n vnet-web --resource-type Microsoft.Network/virtualNetworks --set name=vnet-app --query name -o tsv
az vm update -g $rg -n vm-web01 --set name=vm-app01 --query name -o tsv
az vm update -g $rg -n vm-web01 --set osProfile.computerName=app01   # PropertyChangeNotAllowed

# 2. OSの中でホスト名を変え、Azure側の2つの値を比べる
az vm run-command invoke -g $rg -n vm-web01 --command-id RunShellScript --scripts "sudo hostnamectl set-hostname app01 && hostname" --query "value[0].message" -o tsv
az vm show -g $rg -n vm-web01 --query osProfile.computerName -o tsv
az vm get-instance-view -g $rg -n vm-web01 --query instanceView.computerName -o tsv

# 3. VMだけ消し、ディスクとNICから新しい名前で作る（削除オプションは Detach で作成済み）
az vm delete -g $rg -n vm-web01 --yes -o none
az vm create -g $rg -n vm-app01 --attach-os-disk osdisk-web01 --os-type linux --nics nic-web01 --size Standard_B1s --query "{state:powerState,ip:privateIpAddress}" -o tsv

# 4. 別のリソースグループへ移す（IDのRGの部分が変わる）
az group create -n rg-rename2-demo -l japaneast --tags expires=$(date -d tomorrow +%F) -o none
id=$(az network nsg create -g $rg -n nsg-move --query NewNSG.id -o tsv)
az resource move --destination-group rg-rename2-demo --ids "$id"
az network nsg show -g rg-rename2-demo -n nsg-move --query id -o tsv
