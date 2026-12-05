#!/usr/bin/env bash
# ④ もう一度検証してから、シナリオを実行する（実行 ID は .state に残す）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az chaos scenario config validate -g "$RG" --workspace-name "$WS" --scenario-name "$SC" -n "$CF" \
  --query "properties.status" -o tsv
echo "開始（UTC）: $(date -u +%FT%TZ)"
RUN_ID=$(az chaos scenario run start -g "$RG" --workspace-name "$WS" --scenario-name "$SC" \
  --config-name "$CF" --no-wait -o none && az chaos scenario run list -g "$RG" --workspace-name "$WS" --scenario-name "$SC" --query "sort_by(@,&properties.startTime)[-1].name" -o tsv)
echo "RUN_ID=$RUN_ID" > "$STATE"
echo "実行 ID: $RUN_ID"
