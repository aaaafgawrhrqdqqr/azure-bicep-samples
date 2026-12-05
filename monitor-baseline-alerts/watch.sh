#!/usr/bin/env bash
# ④ 1 分ごとに、rg-ab-demo のアラート ルール（作成時刻）と、ポリシーの準拠状態を表示する
export MSYS_NO_PATHCONV=1
source .state
while true; do
  echo "== $(date -u +%T)Z"
  az resource list -g $RG --resource-type Microsoft.Insights/metricAlerts --query "[].[name,createdTime]" -o tsv
  az resource list -g $RG --resource-type Microsoft.Insights/activityLogAlerts --query "[].[name,createdTime]" -o tsv
  az policy state list -g $RG --filter "policyAssignmentName eq 'amba-storage' or policyAssignmentName eq 'amba-keymgmt'" \
    --query "[].[policyDefinitionReferenceId,complianceState,resourceId]" -o tsv 2>/dev/null | sort | uniq
  sleep ${1:-60}
done
