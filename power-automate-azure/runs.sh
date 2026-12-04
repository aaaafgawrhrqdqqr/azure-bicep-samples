#!/usr/bin/env bash
# ロジック アプリの最近の実行と、トリガーの確認（ポーリング）の記録を見る
# 使い方: ./runs.sh la-pf-sp
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
W=${1:-la-pf-sp}
B=$ARM/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/$W
echo "--- 実行（runs）"
az rest --method get --url "$B/runs?api-version=$API_LA&\$top=10" \
  --query "value[].{start:properties.startTime,status:properties.status}" -o table
T=$(az rest --method get --url "$B/triggers?api-version=$API_LA" --query "value[0].name" -o tsv)
echo "--- トリガーの確認（histories、Skipped は新しいアイテムなし）"
az rest --method get --url "$B/triggers/$T/histories?api-version=$API_LA&\$top=10" \
  --query "value[].{start:properties.startTime,status:properties.status,fired:properties.fired}" -o table
