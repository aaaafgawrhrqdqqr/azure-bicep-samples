#!/usr/bin/env bash
# ② サブスクリプションのコストを、毎日（月初からの累計）CSV でストレージへ出すエクスポートを作り、すぐに 1 回実行する
#    Exports REST API を az rest で呼ぶ（az costmanagement 拡張は使わない）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
STG_ID=$(az storage account show -g "$RG" -n "$STG" --query id -o tsv)
trap "rm -f .export-body.json" EXIT
SCOPE="/subscriptions/$SUB"
FROM=$(date -u +%Y-%m-%dT00:00:00Z); TO=$(date -u -d '+1 year' +%Y-%m-%dT00:00:00Z)
cat > .export-body.json <<JSON
{
  "properties": {
    "schedule": { "status": "Active", "recurrence": "Daily",
                  "recurrencePeriod": { "from": "$FROM", "to": "$TO" } },
    "format": "Csv",
    "partitionData": true,
    "dataOverwriteBehavior": "OverwritePreviousReport",
    "compressionMode": "None",
    "deliveryInfo": { "destination": { "resourceId": "$STG_ID", "container": "$CONTAINER", "rootFolderPath": "subscription" } },
    "definition": { "type": "ActualCost", "timeframe": "MonthToDate",
                    "dataSet": { "granularity": "Daily", "configuration": { "dataVersion": "2021-10-01" } } }
  }
}
JSON
az rest --method put --url "https://management.azure.com$SCOPE/providers/Microsoft.CostManagement/exports/$EXPORT?api-version=$API_EXPORT" \
  --body @.export-body.json --query "{name:name,status:properties.schedule.status}" -o table
# 作った直後は 429 が返ることがあるので、60 秒おきに 5 回まで試す
for i in 1 2 3 4 5; do
  az rest --method post --url "https://management.azure.com$SCOPE/providers/Microsoft.CostManagement/exports/$EXPORT/run?api-version=$API_EXPORT" -o none && break
  sleep 60
done
echo "実行を依頼した: $(date -u +%FT%TZ)（データが出るまで最大 4 時間ほど）"
