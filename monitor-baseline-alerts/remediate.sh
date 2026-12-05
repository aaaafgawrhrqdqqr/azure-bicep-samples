#!/usr/bin/env bash
# ⑤ 前からあるリソースのために、割り当てごと・ポリシーごとに修復タスクを作る（準拠状態を評価し直してから修復）
set -euo pipefail
export MSYS_NO_PATHCONV=1
source .state
for a in amba-storage amba-keymgmt; do
  set=$(az policy assignment show -g $RG -n $a --query policyDefinitionId -o tsv | tr -d '\r'); set=${set##*/}
  for ref in $(az policy set-definition show -n $set --query "policyDefinitions[].policyDefinitionReferenceId" -o tsv | tr -d '\r'); do
    az policy remediation create -g $RG -n "rem-$a-$ref" --policy-assignment $a --definition-reference-id $ref \
      --resource-discovery-mode ReEvaluateCompliance --query "[name,provisioningState]" -o tsv || true
  done
done
echo "$(date -u +%FT%TZ) remediation created" | tee -a created.log
