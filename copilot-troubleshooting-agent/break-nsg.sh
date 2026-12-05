#!/usr/bin/env bash
# ① NSG に優先度 100 で 22 番を拒否するルールを足す（SSH がタイムアウトになる）
set -uo pipefail
RG=${RG:-rg-ts-demo}; VM=${VM:-vm-ts-linux}
az network nsg rule create -g "$RG" --nsg-name "${VM}NSG" -n DenySSH-Test --priority 100 \
  --source-address-prefixes '*' --destination-port-ranges 22 --access Deny --protocol Tcp \
  --query provisioningState -o tsv
sleep 20
PIP=$(az vm show -g "$RG" -n "$VM" -d --query publicIps -o tsv)
ssh -o ConnectTimeout=10 azureuser@"$PIP" "echo ok"; echo "exit=$?"
