#!/usr/bin/env bash
# 公式のサンプル（共通アラート スキーマのメトリック アラート）をロジック アプリに送り、組み立てたカードを表示する
# teamsUrl が空のあいだは Teams に送らない。トリガーの URL（SAS 付き）は表示しない
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-tn-demo}
SUB=$(az account show --query id -o tsv)
BASE="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/la-tn"
TRIGGER=$(az rest --method post --url "$BASE/triggers/manual/listCallbackUrl?api-version=2019-05-01" --query value -o tsv)
# 引数でサンプルを選べる（既定は発火。解決は sample-resolved.json）
curl -s -w "\nPOST %{http_code}\n" -H "Content-Type: application/json" --data @${1:-sample-fired.json} "$TRIGGER" | tail -1
# 実行が終わるまで待つ（az の呼び出し 1 回に数秒かかるので、そのまま繰り返す）
for i in $(seq 1 20); do
  RUN=$(az rest --method get --url "$BASE/runs?api-version=2019-05-01&\$top=1" --query "value[0].name" -o tsv)
  ST=$(az rest --method get --url "$BASE/runs/$RUN?api-version=2019-05-01" --query "properties.status" -o tsv)
  [ "$ST" != "Running" ] && break
done
echo "run $ST"
az rest --method get --url "$BASE/runs/$RUN/actions?api-version=2019-05-01" --query "value[].[name,properties.status]" -o tsv
LINK=$(az rest --method get --url "$BASE/runs/$RUN/actions/Card?api-version=2019-05-01" --query "properties.outputsLink.uri" -o tsv)
curl -s "$LINK" | python -X utf8 -c "import json,sys; print(json.dumps(json.load(sys.stdin), ensure_ascii=False, indent=1))"
