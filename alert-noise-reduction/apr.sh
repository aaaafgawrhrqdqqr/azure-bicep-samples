#!/usr/bin/env bash
# アラート処理ルール：メンテナンスの時間帯だけ、RG 内のアラートの通知（アクション グループ）を止める
# az monitor alert-processing-rule は拡張機能（alertsmanagement）が要るので、拡張なしの az rest で作る
# 使い方：bash apr.sh "2026-12-04T09:00:00" "2026-12-04T12:00:00"（日本時間）
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-at-demo}
FROM=$1; UNTIL=$2
RG_ID=$(az group show -n $RG --query id -o tsv)
cat > apr-body.json <<JSON
{
  "location": "Global",
  "properties": {
    "scopes": ["$RG_ID"],
    "schedule": {
      "effectiveFrom": "$FROM",
      "effectiveUntil": "$UNTIL",
      "timeZone": "Tokyo Standard Time"
    },
    "actions": [{ "actionType": "RemoveAllActionGroups" }],
    "enabled": true,
    "description": "maintenance window demo"
  }
}
JSON
az rest --method put \
  --url "https://management.azure.com${RG_ID}/providers/Microsoft.AlertsManagement/actionRules/apr-at-maintenance?api-version=2021-08-08" \
  --body @apr-body.json \
  --query "{name:name, action:properties.actions[0].actionType, from:properties.schedule.effectiveFrom, until:properties.schedule.effectiveUntil, tz:properties.schedule.timeZone, enabled:properties.enabled}" -o table
