#!/usr/bin/env bash
# ②' アクティビティ ログ アラートのポリシーはサブスクリプションへのデプロイ（専用のリソース グループも作る）なので、
#     割り当ての ID に、定義の roleDefinitionIds と同じ「監視ポリシー共同作成者」をサブスクリプションで付ける
set -euo pipefail
export MSYS_NO_PATHCONV=1
source .state
SUB=$(az account show --query id -o tsv)
for a in amba-storage amba-keymgmt; do
  p=$(az policy assignment show -g $RG -n $a --query identity.principalId -o tsv)
  az role assignment create --assignee-object-id $p --assignee-principal-type ServicePrincipal \
    --role 47be4a87-7950-4631-9daf-b664a405f074 --scope /subscriptions/$SUB --query roleDefinitionName -o tsv
done
echo "$(date -u +%FT%TZ) role at subscription" | tee -a created.log
