#!/usr/bin/env bash
# Log Analytics ワークスペース law-aim に KQL を投げる（az rest。拡張機能は使わない）
# 使い方: bash q.sh '<KQL>'
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG="${RG:-rg-aim-demo}"
WS=$(az resource show -g "$RG" -n law-aim --resource-type Microsoft.OperationalInsights/workspaces --query properties.customerId -o tsv)
BODY=$(python -c 'import json,sys; print(json.dumps({"query": sys.argv[1]}))' "$1")
az rest --method post --url "https://api.loganalytics.io/v1/workspaces/$WS/query" \
  --resource https://api.loganalytics.io --body "$BODY" -o json \
| python -X utf8 -c '
import json,sys
d = json.load(sys.stdin)
for t in d.get("tables", []):
    cols = [c["name"] for c in t["columns"]]
    print(" | ".join(cols))
    for r in t["rows"]:
        print(" | ".join("" if v is None else str(v) for v in r))
'
