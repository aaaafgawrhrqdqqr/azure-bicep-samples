#!/usr/bin/env bash
# ⑤ NSG に「TCP 80 拒否」（優先度 150）を足す／消す。使い方：./nsg.sh deny | ./nsg.sh remove
set -e; . ./env.sh
if [ "$1" = deny ]; then
  az network nsg rule create -g "$RG" --nsg-name "$NSG" -n deny-80 --priority 150 \
    --direction Inbound --access Deny --protocol Tcp --source-address-prefixes '*' \
    --destination-port-ranges 80 --query provisioningState -o tsv
else
  az network nsg rule delete -g "$RG" --nsg-name "$NSG" -n deny-80
fi
echo "nsg $1 $(date -u +%T)Z" | tee -a changes.log
