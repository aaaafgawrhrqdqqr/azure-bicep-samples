#!/usr/bin/env bash
# ④ パイプラインを実行し、終わるまで 1 分ごとに状態を表示する（最低 45 分ほどかかる）
#    ※Microsoft Graph Data Connect の課金：実行ごとに取り出したオブジェクト 1,000 件単位（端数は切り上げ）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
RUN=$(az rest --method post --url "$(adf /pipelines/PL_CopyMessages/createRun)" --query runId -o tsv)
echo "RUN=$RUN" >> "$STATE"; echo "開始：$(date -u +%FT%TZ)"
while :; do
  S=$(az rest --method get --url "$(adf /pipelineruns/$RUN)" --query status -o tsv)
  echo "$(date -u +%T) $S"
  case "$S" in Succeeded|Failed|Cancelled) break;; esac
  sleep 60
done
./05-check.sh
