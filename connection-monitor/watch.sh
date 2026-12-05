#!/usr/bin/env bash
# ⑥ 30 秒ごとに、最新のテスト結果（Log Analytics）と、発生中のアラートを表示する
. ./env.sh
WSID=$(az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query customerId -o tsv)
Q='NWConnectionMonitorTestResult
| where TimeGenerated > ago(5m)
| extend Ingested = ingestion_time()
| summarize arg_max(TimeGenerated, *) by TestGroupName
| project TimeGenerated, Ingested, TestGroupName, TestResult, ChecksFailed, ChecksTotal, AvgRoundTripTimeMs'
while true; do
  echo "== $(date -u +%T)Z"
  az monitor log-analytics query -w "$WSID" --analytics-query "$Q" \
    --query "[].[TimeGenerated,Ingested,TestGroupName,TestResult,ChecksFailed,ChecksTotal,AvgRoundTripTimeMs]" -o tsv
  az rest --method get --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?api-version=2019-05-05-preview&targetResourceGroup=$NWRG&timeRange=1h" \
    --query "value[].[properties.essentials.alertRule,properties.essentials.monitorCondition,properties.essentials.startDateTime]" -o tsv | sed 's#.*/##'
  sleep 30
done
