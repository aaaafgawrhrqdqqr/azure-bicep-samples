#!/usr/bin/env bash
# ログ検索アラートとメトリック アラートの比較（作成 1/2：アプリ、ワークスペース、診断設定、メトリック アラート）
# 前提：az login 済み。Git Bash では先に export MSYS_NO_PATHCONV=1。拡張機能は使わない
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-ac-demo}
LOC=${LOC:-japanwest}
APP=${APP:-app-ac-$RANDOM}
echo "APP=$APP" > ./env.txt

# ① 監視対象：無料の App Service（F1、Linux）に、/err で 500 を返すアプリを置く
az group create -n $RG -l $LOC -o none
az appservice plan create -g $RG -n plan-ac -l $LOC --sku F1 --is-linux -o none
az webapp create -g $RG -p plan-ac -n $APP --runtime "NODE:22-lts" -o none
python -c "import shutil; shutil.make_archive('app', 'zip', 'app')"
az webapp deploy -g $RG -n $APP --src-path app.zip --type zip -o none
APP_ID=$(az webapp show -g $RG -n $APP --query id -o tsv)

# ② Log Analytics ワークスペースと、HTTP ログを送る診断設定（AppServiceHTTPLogs テーブルに入る）
az monitor log-analytics workspace create -g $RG -n law-ac -l $LOC -o none
LAW_ID=$(az monitor log-analytics workspace show -g $RG -n law-ac --query id -o tsv)
az monitor diagnostic-settings create -n diag-ac --resource $APP_ID --workspace $LAW_ID \
  --logs '[{"category":"AppServiceHTTPLogs","enabled":true}]' -o none

# ③ 通知先：受信者なしのアクション グループ（発火は履歴で確かめる）
az monitor action-group create -g $RG -n ag-ac --short-name agac -o none
AG_ID=$(az monitor action-group show -g $RG -n ag-ac --query id -o tsv)

# ④ メトリック アラート：5 分間の Http5xx の合計が 10 を超えたら（1 分ごとに評価）
az monitor metrics alert create -g $RG -n alert-ac-metric --scopes $APP_ID \
  --condition "total Http5xx > 10" \
  --window-size 5m --evaluation-frequency 1m --severity 3 \
  --action $AG_ID --description "metric alert: Http5xx > 10 in 5 min" -o none

az monitor metrics alert list -g $RG --query "[].{name:name,freq:evaluationFrequency,window:windowSize}" -o table
echo "アプリ: https://$APP.azurewebsites.net/  （次は bash load.sh 3 で HTTP ログを流してから、bash create-log-alerts.sh）"
