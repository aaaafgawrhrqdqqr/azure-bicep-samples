#!/usr/bin/env bash
# エンティティの状態の移り変わりと、シグナルの値の履歴を表示する（REST の getHistory / getSignalHistory）
set -euo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")"; source hm.env
API=2026-11-01
SUB=$(az account show --query id -o tsv)
BASE="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.CloudHealth/healthmodels/$HM"

echo "== WebApp の状態の移り変わり"
az rest --method post --url "$BASE/entities/WebApp/getHistory?api-version=$API" --body '{}' \
  --query "history[].{at:occurredAt,from:previousState,to:newState}" -o table

echo "== http-4xx シグナルの履歴"
az rest --method post --url "$BASE/entities/WebApp/getSignalHistory?api-version=$API" \
  --body '{"signalName":"http-4xx"}' \
  --query "history[].{at:occurredAt,state:healthState,value:value}" -o table

echo "== App Service のメトリック（1 分ごとの合計、直近 40 分）"
APP_ID=$(az webapp show -g "$RG" -n "$APP" --query id -o tsv)
az monitor metrics list --resource "$APP_ID" --metrics Requests Http4xx \
  --aggregation Total --interval PT1M --offset 40m \
  --query "value[].{metric:name.value,total:sum(timeseries[].data[].total)}" -o table
