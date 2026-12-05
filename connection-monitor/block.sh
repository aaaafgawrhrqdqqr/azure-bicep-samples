#!/usr/bin/env bash
# ④ NSG で vm-cn-b への TCP 22 を拒否する（受信の規則。時刻は changes.log に残す）
set -e; . ./env.sh
IPB=$(az vm list-ip-addresses -g "$RG" -n vm-cn-b --query "[0].virtualMachine.network.privateIpAddresses[0]" -o tsv)
echo "$(date -u +%FT%TZ) block tcp22 -> $IPB" | tee -a changes.log
az network nsg rule create -g "$RG" --nsg-name "$NSG" -n deny-ssh-to-b --priority 100 \
  --direction Inbound --access Deny --protocol Tcp --source-address-prefixes VirtualNetwork \
  --destination-address-prefixes "$IPB" --destination-port-ranges 22 --query provisioningState -o tsv
echo "$(date -u +%FT%TZ) rule created" | tee -a changes.log
