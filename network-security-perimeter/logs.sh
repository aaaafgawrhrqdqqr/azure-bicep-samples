#!/bin/bash
# NSPAccessLogs を集計する（Log Analytics の Query API）
export MSYS_NO_PATHCONV=1
WS=$(az monitor log-analytics workspace show -n law-nsp-demo -g rg-nsp-demo --query customerId -o tsv)
Q=${1:-"NSPAccessLogs | where TimeGenerated > ago(3h) | extend r=tostring(split(ServiceResourceId,'/')[8]) | summarize n=count(), t0=min(TimeGenerated) by Category, r, OperationName | order by t0 asc"}
az rest --method post --url "https://api.loganalytics.io/v1/workspaces/$WS/query" --resource https://api.loganalytics.io \
  --body "{\"query\":$(python -c 'import json,sys;print(json.dumps(sys.argv[1]))' "$Q")}" \
  --query "tables[0].rows" -o tsv 2>&1 | sed -E 's/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/x.x.x.x/g'
