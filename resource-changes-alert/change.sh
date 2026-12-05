#!/usr/bin/env bash
# ③ 危険な変更を 2 つ行う（NSG に Internet からの 22 番を許可、Blob のパブリック アクセスを許可）
set -e; . ./env.sh
NAME=${1:-allow-ssh-any}
echo "$(date -u +%FT%TZ) nsg rule $NAME" | tee -a changes.log
az network nsg rule create -g "$RG" --nsg-name nsg-rc-demo -n "$NAME" --priority ${PRIO:-110} \
  --direction Inbound --access Allow --protocol Tcp --source-address-prefixes Internet \
  --destination-port-ranges 22 --query provisioningState -o tsv
echo "$(date -u +%FT%TZ) allowBlobPublicAccess true" | tee -a changes.log
az storage account update -g "$RG" -n "$STG" --allow-blob-public-access true --query allowBlobPublicAccess -o tsv
