export MSYS_NO_PATHCONV=1
# 検証の土台：VNet、確認用の Linux VM（B1s、パブリック IP なし）、プライベート DNS ゾーン、Log Analytics ワークスペース
RG=rg-ds-demo
LOC=japaneast
az group create -n $RG -l $LOC -o none
# VM から apt を使えるよう、サブネットは既定の送信アクセスを有効にする
az network vnet create -g $RG -n vnet-ds -l $LOC --address-prefixes 10.70.0.0/16 -o none
az network vnet subnet create -g $RG --vnet-name vnet-ds -n snet-vm --address-prefixes 10.70.1.0/24 --default-outbound true -o none
az vm create -g $RG -n vm-ds -l $LOC --image Ubuntu2404 --size Standard_B1s \
  --vnet-name vnet-ds --subnet snet-vm --public-ip-address "" --nsg "" \
  --admin-username azureuser --generate-ssh-keys --query privateIpAddress -o tsv
# プライベート DNS ゾーン ds.internal（ポリシーがプライベートの名前解決にも効くかを見る）
az network private-dns zone create -g $RG -n ds.internal -o none
az network private-dns link vnet create -g $RG -z ds.internal -n link-ds -v vnet-ds -e false -o none
az network private-dns record-set a add-record -g $RG -z ds.internal -n app -a 10.70.1.50 -o none
az network private-dns record-set a add-record -g $RG -z ds.internal -n secret -a 10.70.1.60 -o none
# CNAME の先がブロック対象なら、元の名前もブロックされるかを見る
az network private-dns record-set cname set-record -g $RG -z ds.internal -n alias -c example.com -o none
az monitor log-analytics workspace create -g $RG -n law-ds -l $LOC --query provisioningState -o tsv
