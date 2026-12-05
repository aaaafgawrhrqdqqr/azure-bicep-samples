#!/usr/bin/env bash
# ② アラート ルールを 3 つ作る
#   sqr-rc-arg-reader   : arg() のログ検索アラート。マネージド ID に RG の閲覧者＋ワークスペースの Log Analytics 閲覧者
#   sqr-rc-arg-noreader : 同じクエリ。マネージド ID に Log Analytics 閲覧者だけ（閲覧者なし）
#   ala-rc-nsgrule      : アクティビティ ログ アラート（NSG の規則の書き込み）
set -e; . ./env.sh
WID=$(az monitor log-analytics workspace show -g "$RG" -n law-rc-demo --query id -o tsv)
for n in sqr-rc-arg-reader sqr-rc-arg-noreader; do
  python - "$n" "$WID" "$LOC" > "rule-$n.json" <<'PY'
import json, sys
n, wid, loc = sys.argv[1:4]
q = open('alert.kql', encoding='utf-8').read()
print(json.dumps({"location": loc, "identity": {"type": "SystemAssigned"}, "properties": {
  "displayName": n, "severity": 2, "enabled": True, "autoMitigate": True,
  "evaluationFrequency": "PT5M", "windowSize": "PT5M", "scopes": [wid],
  "criteria": {"allOf": [{"query": q, "timeAggregation": "Count", "operator": "GreaterThan", "threshold": 0,
    "failingPeriods": {"numberOfEvaluationPeriods": 1, "minFailingPeriodsToAlert": 1}}]}}}))
PY
  PID=$(az rest --method put --headers Content-Type=application/json \
    --url "https://management.azure.com$RGID/providers/Microsoft.Insights/scheduledQueryRules/$n?api-version=2023-12-01" \
    --body @"rule-$n.json" --query identity.principalId -o tsv | tr -d '\r')
  az role assignment create --assignee-object-id "$PID" --assignee-principal-type ServicePrincipal \
    --role "Log Analytics Reader" --scope "$WID" -o none && echo "$n: Log Analytics 閲覧者（ワークスペース）"
  if [ "$n" = sqr-rc-arg-reader ]; then
    az role assignment create --assignee-object-id "$PID" --assignee-principal-type ServicePrincipal \
      --role "Reader" --scope "$RGID" -o none && echo "$n: 閲覧者（$RG）"
  fi
done
az monitor activity-log alert create -g "$RG" -n ala-rc-nsgrule --scope "$RGID" \
  --condition "category=Administrative and operationName=Microsoft.Network/networkSecurityGroups/securityRules/write and status=Succeeded" \
  -o none && echo "ala-rc-nsgrule: 作成"
