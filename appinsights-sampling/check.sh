#!/usr/bin/env bash
# ワークスペースの AppRequests を、ロール名ごとに集計する
# 使い方: bash check.sh            … 行数、itemCount の合計、課金サイズ
#         bash check.sh usage      … Usage テーブル（課金対象の量）
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-sp-demo}
LAW=${LAW:-law-sp-demo}
WS=$(az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query customerId -o tsv)

if [ "${1:-}" = "usage" ]; then
  Q='Usage
| where TimeGenerated > ago(1d) and IsBillable
| summarize MB = round(sum(Quantity), 3) by DataType
| order by MB desc'
else
  Q='AppRequests
| where TimeGenerated > ago(1d)
| summarize Rows = count(), Estimated = sum(ItemCount),
    Failed = countif(Success == false), FailedEst = sumif(ItemCount, Success == false),
    KB = round(sum(_BilledSize) / 1024.0, 1) by AppRoleName
| order by AppRoleName asc'
fi

# az monitor log-analytics query は拡張機能なので、クエリ API を az rest で呼ぶ
BODY=$(python -c 'import json,sys; print(json.dumps({"query": sys.argv[1]}))' "$Q")
az rest --method post --resource https://api.loganalytics.io \
  --url "https://api.loganalytics.io/v1/workspaces/$WS/query" \
  --headers Content-Type=application/json --body "$BODY" -o json |
python -c '
import json, sys
t = json.load(sys.stdin)["tables"][0]
rows = [[c["name"] for c in t["columns"]]] + [[str(v) for v in r] for r in t["rows"]]
w = [max(len(r[i]) for r in rows) for i in range(len(rows[0]))]
for r in rows:
    print("  ".join(v.ljust(w[i]) for i, v in enumerate(r)).rstrip())
'
