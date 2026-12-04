#!/usr/bin/env bash
# ロジック アプリの実行ごとに、開始・終了の時刻（日本時間）と、Teams への POST の結果を表示する
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-tn-demo}
SUB=$(az account show --query id -o tsv)
BASE="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/la-tn"
for RUN in $(az rest --method get --url "$BASE/runs?api-version=2019-05-01&\$top=${1:-10}" --query "value[].name" -o tsv); do
  az rest --method get --url "$BASE/runs/$RUN/actions/PostToTeams?api-version=2019-05-01" \
    --query "[properties.startTime, properties.endTime, properties.status, properties.outputsLink != null]" -o tsv 2>/dev/null | tr '\t\r\n' '   ' | python -X utf8 -c "
import sys, datetime as t
v = sys.stdin.read().split()
def jst(s): return (t.datetime.fromisoformat(s[:19]) + t.timedelta(hours=9)).strftime('%H:%M:%S') if s and s[0].isdigit() else '-'
print(f'post start {jst(v[0])}  end {jst(v[1])}  {v[2]}') if len(v) >= 3 else print('PostToTeams なし')"
done
