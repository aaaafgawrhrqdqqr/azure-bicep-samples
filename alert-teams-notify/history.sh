#!/usr/bin/env bash
# RG 内で発生したアラートを、ルールごとに発生・解決の時刻（日本時間）で表示する
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-tn-demo}
SUB=$(az account show --query id -o tsv)
az rest --method get \
  --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?api-version=2019-05-05-preview&targetResourceGroup=$RG&timeRange=1d" \
  --query "value[].[properties.essentials.alertRule, properties.essentials.startDateTime, properties.essentials.monitorCondition, properties.essentials.monitorConditionResolvedDateTime]" -o json \
| python -X utf8 -c "
import json, sys, datetime as t
def jst(s): return (t.datetime.fromisoformat(s[:19]) + t.timedelta(hours=9)).strftime('%H:%M:%S') if s else '-'
for r in sorted(json.load(sys.stdin), key=lambda r: r[1]):
    print(f'{r[0].split(\"/\")[-1]:18} fired {jst(r[1])}  {r[2]:9} resolved {jst(r[3])}')"
