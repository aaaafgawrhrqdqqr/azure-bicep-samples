#!/usr/bin/env bash
# HTTP ログが要求から何秒でワークスペースに入ったか（取り込みの遅れ）を、直近 1 時間の 5xx を 1 分ごとに集計する
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-ac-demo}
WS=$(az monitor log-analytics workspace show -g $RG -n law-ac --query customerId -o tsv)
Q='AppServiceHTTPLogs | where TimeGenerated > ago(1h) and ScStatus >= 500 | extend lagSec = datetime_diff("second", ingestion_time(), TimeGenerated) | summarize rows = count(), minLagSec = min(lagSec), avgLagSec = round(avg(lagSec), 0), maxLagSec = max(lagSec) by bin(TimeGenerated, 1m) | extend jst = format_datetime(TimeGenerated + 9h, "HH:mm")'
python -c "import json,sys; json.dump({'query': sys.argv[1]}, open('q.json','w'))" "$Q"
az rest --method post --resource https://api.loganalytics.io \
  --url "https://api.loganalytics.io/v1/workspaces/$WS/query" --body @q.json \
  --query "tables[0].rows" -o json | python -X utf8 -c "
import json, sys
for r in json.load(sys.stdin): print(f'{r[5]}~ (JST)  rows {r[1]}  lag min {r[2]}s avg {r[3]}s max {r[4]}s')"
rm -f q.json
