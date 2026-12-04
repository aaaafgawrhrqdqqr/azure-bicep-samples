#!/usr/bin/env bash
# 作成 2/2：Teams のワークフローの Webhook の URL をロジック アプリに渡し、アクション グループにロジック アプリを足す
# 使い方：export TEAMS_WEBHOOK_URL='<ワークフローの URL>'（画面に出さない・保存しない）→ bash connect-teams.sh
set -euo pipefail
export MSYS_NO_PATHCONV=1
: "${TEAMS_WEBHOOK_URL:?TEAMS_WEBHOOK_URL を環境変数で渡してください}"
RG=${RG:-rg-tn-demo}
LOC=${LOC:-japanwest}
SUB=$(az account show --query id -o tsv)
BASE="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/la-tn"

# ① ロジック アプリの teamsUrl（securestring）に URL を入れ直す
az rest --method put --url "$BASE?api-version=2019-05-01" --body "$(python make-workflow.py $LOC)" -o none

# ② アクション グループにロジック アプリの受信者を足す（共通アラート スキーマを有効）
LA_ID=$(az rest --method get --url "$BASE?api-version=2019-05-01" --query id -o tsv)
CB=$(az rest --method post --url "$BASE/triggers/manual/listCallbackUrl?api-version=2019-05-01" --query value -o tsv)
# すでに足してあれば足さない（同じ受信者を足すと DuplicateLogicAppCallbackUrl になる）
if ! az monitor action-group show -g $RG -n ag-tn --query "logicAppReceivers[].name" -o tsv | tr -d '\r' | grep -qx to-teams; then
  az monitor action-group update -g $RG -n ag-tn \
    --add-action logicapp to-teams "$LA_ID" "$CB" usecommonalertschema -o none
fi
az monitor action-group show -g $RG -n ag-tn --query "logicAppReceivers[].{name:name,commonSchema:useCommonAlertSchema}" -o table
# URL の値は出さない（securestring は API でも返らない）
echo "TEAMS_WEBHOOK_URL の長さ: ${#TEAMS_WEBHOOK_URL}"
