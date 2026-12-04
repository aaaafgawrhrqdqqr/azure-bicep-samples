#!/usr/bin/env bash
# 正常性モデルのルートと WebApp の状態、シグナルの値を 20 秒ごとに表示する（Ctrl+C で止める）
# 使い方: bash watch.sh [回数]
set -euo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")"; source hm.env
API=2026-11-01
SUB=$(az account show --query id -o tsv)
BASE="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.CloudHealth/healthmodels/$HM"
Q="[properties.healthState, properties.signalGroups.azureResource.signals[0].status.value]"
N=${1:-100000}
for ((i = 0; i < N; i++)); do
  web=$(az rest --url "$BASE/entities/WebApp?api-version=$API" --query "$Q" -o tsv | tr -d '\r' | paste -sd' ')
  root=$(az rest --url "$BASE/entities/$HM?api-version=$API" --query "properties.healthState" -o tsv | tr -d '\r')
  echo "$(date -u +%H:%M:%S) root=$root webapp=${web% *} 値 ${web#* }"
  if (( i + 1 < N )); then sleep 20; fi
done
