#!/usr/bin/env bash
# RG 内のアラートごとに、履歴（発生・アクション グループの実行／抑制・解決）を日本時間で表示する
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-at-demo}
SUB=$(az account show --query id -o tsv)
for AID in $(az rest --method get \
  --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?api-version=2019-05-05-preview&targetResourceGroup=$RG&timeRange=1d" \
  --query "value[].id" -o tsv); do
  az rest --method get --url "https://management.azure.com${AID}/history?api-version=2019-05-05-preview" \
    --query "properties.modifications[].[modifiedAt, modificationEvent, description]" -o json \
  | python -X utf8 -c "
import json, sys, datetime as t
for m in reversed(json.load(sys.stdin)):
    jst = t.datetime.fromisoformat(m[0][:19]) + t.timedelta(hours=9)
    print(jst.strftime('%H:%M:%S'), m[1], '|', m[2])
print('-')"
done
