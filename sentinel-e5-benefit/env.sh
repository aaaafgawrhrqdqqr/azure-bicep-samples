# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1           # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-se-demo}
LOC=${LOC:-japaneast}
WS=${WS:-law-se}
SUB=$(az account show --query id -o tsv)
WSID="/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.OperationalInsights/workspaces/$WS"

# Log Analytics のクエリ（az monitor log-analytics query の拡張を使わず、REST で実行する）
laq() {
  local cid body
  cid=$(az monitor log-analytics workspace show -g "$RG" -n "$WS" --query customerId -o tsv)
  body=.query.json
  python -c 'import json,sys;print(json.dumps({"query":sys.argv[1],"timespan":sys.argv[2]}))' "$1" "${2:-P7D}" > "$body"
  az rest --method post --resource https://api.loganalytics.io \
    --url "https://api.loganalytics.io/v1/workspaces/$cid/query" --body "@$body" \
    -o json | python -c '
import json,sys
t = (json.load(sys.stdin).get("tables") or [{"columns": [], "rows": []}])[0]
cols, rows = [c["name"] for c in t["columns"]], t["rows"]
print("\t".join(cols) if cols else "(テーブルなし)")
for r in rows: print("\t".join("" if v is None else str(v) for v in r))'
  rm -f "$body"
}
