#!/usr/bin/env bash
# 作成 2/2：ログ検索アラート（評価頻度 5 分と 1 分の 2 本）。拡張機能を使わず az rest で作る
# 1 分の頻度は、テーブルにデータが入っていないと作れないので、load.sh で HTTP ログを流してから実行する
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-ac-demo}
LOC=${LOC:-japanwest}
SUB=$(az account show --query id -o tsv)
LAW_ID=$(az monitor log-analytics workspace show -g $RG -n law-ac --query id -o tsv)
AG_ID=$(az monitor action-group show -g $RG -n ag-ac --query id -o tsv)
QUERY='AppServiceHTTPLogs | where ScStatus >= 500'

for FREQ in 5 1; do
  NAME=alert-ac-log$FREQ
  cat > body.json <<JSON
{
  "location": "$LOC",
  "properties": {
    "displayName": "$NAME",
    "description": "log search alert: 5xx > 10 in 5 min (every $FREQ min)",
    "severity": 3,
    "enabled": true,
    "scopes": ["$LAW_ID"],
    "evaluationFrequency": "PT${FREQ}M",
    "windowSize": "PT5M",
    "criteria": { "allOf": [ {
      "query": "$QUERY",
      "timeAggregation": "Count",
      "operator": "GreaterThan",
      "threshold": 10,
      "failingPeriods": { "numberOfEvaluationPeriods": 1, "minFailingPeriodsToAlert": 1 }
    } ] },
    "autoMitigate": true,
    "actions": { "actionGroups": ["$AG_ID"] }
  }
}
JSON
  az rest --method put \
    --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/scheduledQueryRules/$NAME?api-version=2023-12-01" \
    --body @body.json --query "{name:name, freq:properties.evaluationFrequency, window:properties.windowSize}" -o tsv
done
rm -f body.json
