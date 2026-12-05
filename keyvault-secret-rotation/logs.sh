#!/usr/bin/env bash
# ⑤ 関数のログ（Application Insights の traces）から、届いたイベントと処理の結果を表示する
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
APP=$(az resource show -g "$RG" -n "$FUNC" --resource-type Microsoft.Insights/components --query properties.AppId -o tsv)
Q="traces | where message startswith 'event type' or message startswith 'skip' or message startswith 'rotated' | project timestamp, message | order by timestamp asc"
az rest --method post --resource https://api.applicationinsights.io \
  --url "https://api.applicationinsights.io/v1/apps/$APP/query" \
  --body "$(python -c 'import json,sys;print(json.dumps({"query":sys.argv[1],"timespan":"P1D"}))' "$Q")" \
  --query "tables[0].rows[]" -o tsv
