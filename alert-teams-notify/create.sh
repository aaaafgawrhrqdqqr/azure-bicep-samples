#!/usr/bin/env bash
# アラートを Teams に通知する（作成 1/2：監視対象のアプリ、ロジック アプリ、アクション グループ、メトリック アラート）
# 前提：az login 済み。Git Bash では先に export MSYS_NO_PATHCONV=1。拡張機能は使わない
# この時点では Teams にはまだ送らない（ロジック アプリの teamsUrl が空のため）。Teams 側は connect-teams.sh で
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-tn-demo}
LOC=${LOC:-japanwest}
APP=${APP:-app-tn-$RANDOM}
echo "APP=$APP" > ./env.txt
SUB=$(az account show --query id -o tsv)

# ① 監視対象：無料の App Service（F1、Linux）に、/err で 500 を返すアプリを置く
az group create -n $RG -l $LOC -o none
az appservice plan create -g $RG -n plan-tn -l $LOC --sku F1 --is-linux -o none
az webapp create -g $RG -p plan-tn -n $APP --runtime "NODE:22-lts" -o none
python -c "import shutil; shutil.make_archive('app', 'zip', 'app')"
az webapp deploy -g $RG -n $APP --src-path app.zip --type zip -o none
APP_ID=$(az webapp show -g $RG -n $APP --query id -o tsv)

# ② ロジック アプリ（従量課金）：共通アラート スキーマ → アダプティブ カード → Teams のワークフローの Webhook
LA_URL="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/la-tn?api-version=2019-05-01"
az rest --method put --url "$LA_URL" --body "$(python make-workflow.py $LOC)" -o none

# ③ アクション グループ（受信者は connect-teams.sh で足す）
az monitor action-group create -g $RG -n ag-tn --short-name agtn -o none
AG_ID=$(az monitor action-group show -g $RG -n ag-tn --query id -o tsv)

# ④ メトリック アラート：5 分間の Http5xx の合計が 5 を超えたら（1 分ごとに評価、自動で解決）
az monitor metrics alert create -g $RG -n alert-tn-5xx --scopes $APP_ID \
  --condition "total Http5xx > 5" \
  --window-size 5m --evaluation-frequency 1m --severity 2 --auto-mitigate true \
  --action $AG_ID --description "Http5xx > 5 in 5 min" -o none

az resource list -g $RG --query "[].{name:name,type:type}" -o table
echo "アプリ: https://$APP.azurewebsites.net/  （次は bash test-card.sh でカードの形を確かめる）"
