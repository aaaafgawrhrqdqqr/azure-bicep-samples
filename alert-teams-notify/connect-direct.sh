#!/usr/bin/env bash
# 比較用：アクション グループの Webhook から、Teams のワークフローへ直接送る（ロジック アプリを通さない）
# 使い方：export TEAMS_WEBHOOK_URL='<ワークフローの URL>' → bash connect-direct.sh
set -euo pipefail
export MSYS_NO_PATHCONV=1
: "${TEAMS_WEBHOOK_URL:?TEAMS_WEBHOOK_URL を環境変数で渡してください}"
RG=${RG:-rg-tn-demo}
az monitor action-group update -g $RG -n ag-tn \
  --add-action webhook direct-teams "$TEAMS_WEBHOOK_URL" usecommonalertschema -o none
az monitor action-group show -g $RG -n ag-tn --query "webhookReceivers[].{name:name,commonSchema:useCommonAlertSchema}" -o table
