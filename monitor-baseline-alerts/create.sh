#!/usr/bin/env bash
# ① rg-ab-demo（東日本）に、ポリシーを割り当てる前からあるストレージ アカウントと Key Vault を作る
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=rg-ab-demo; LOC=japaneast
SUF=$(printf '%04d' $((RANDOM % 10000)))
SA_OLD=stab${SUF}old; KV=kv-ab-${SUF}
az group create -n $RG -l $LOC --query properties.provisioningState -o tsv
az storage account create -g $RG -n $SA_OLD -l $LOC --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false --query provisioningState -o tsv
az keyvault create -g $RG -n $KV -l $LOC --enable-rbac-authorization true --query properties.provisioningState -o tsv
printf 'RG=%s\nSUF=%s\nSA_OLD=%s\nKV=%s\n' $RG $SUF $SA_OLD $KV > .state
cat .state
