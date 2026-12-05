#!/bin/bash
# ネットワーク セキュリティ境界（NSP）の検証環境を作る：ストレージ・Key Vault・Log Analytics・境界（移行モード）
set -e
export MSYS_NO_PATHCONV=1
RG=rg-nsp-demo; LOC=japaneast; SFX=${SFX:-$RANDOM}
ST=stnspdemo$SFX; KV=kv-nsp-demo-$SFX; LAW=law-nsp-demo; NSP=nsp-demo; PROF=profile-app
ME=$(az ad signed-in-user show --query id -o tsv)
az group create -n $RG -l $LOC --query properties.provisioningState -o tsv
# ストレージ（パブリック アクセスは有効、ファイアウォールは既定のまま＝すべて許可）
az storage account create -n $ST -g $RG -l $LOC --sku Standard_LRS --kind StorageV2 \
  --allow-shared-key-access false --min-tls-version TLS1_2 --query name -o tsv
SID=$(az storage account show -n $ST -g $RG --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User \
  --role "Storage Blob Data Contributor" --scope $SID --query roleDefinitionName -o tsv
# Key Vault（RBAC、パブリック アクセスは有効）
az keyvault create -n $KV -g $RG -l $LOC --enable-rbac-authorization true --query name -o tsv
KID=$(az keyvault show -n $KV --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User \
  --role "Key Vault Secrets Officer" --scope $KID --query roleDefinitionName -o tsv
# アクセス ログの送り先
az monitor log-analytics workspace create -n $LAW -g $RG -l $LOC --query name -o tsv
# 境界・プロファイル・関連付け（移行モード）
az network perimeter create -n $NSP -g $RG -l $LOC --query name -o tsv
az network perimeter profile create -n $PROF -g $RG --perimeter-name $NSP --query name -o tsv
PID=$(az network perimeter profile show -n $PROF -g $RG --perimeter-name $NSP --query id -o tsv)
# API の値は Learning（ポータルの表示は「移行」）
for X in st:$SID kv:$KID; do
  az network perimeter association create -n assoc-${X%%:*} -g $RG --perimeter-name $NSP \
    --private-link-resource "{id:${X#*:}}" --profile "{id:$PID}" --access-mode Learning --query accessMode -o tsv
done
echo "ST=$ST KV=$KV" | tee env.txt
