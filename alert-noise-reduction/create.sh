#!/usr/bin/env bash
# アラートを減らす：動的しきい値とアラート処理ルール（作成）
# 前提：az login 済み。Git Bash では先に export MSYS_NO_PATHCONV=1
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-at-demo}
LOC=${LOC:-japanwest}
APP=${APP:-app-at-$RANDOM}
echo "APP=$APP" > ./env.txt

# ① 監視対象：無料の App Service（F1、Linux）
az group create -n $RG -l $LOC -o none
az appservice plan create -g $RG -n plan-at -l $LOC --sku F1 --is-linux -o none
az webapp create -g $RG -p plan-at -n $APP --runtime "NODE:22-lts" -o none
APP_ID=$(az webapp show -g $RG -n $APP --query id -o tsv)

# ② 通知先：受信者なしのアクション グループ（発火の確認は履歴で行う）
az monitor action-group create -g $RG -n ag-at --short-name agat -o none
AG_ID=$(az monitor action-group show -g $RG -n ag-at --query id -o tsv)

# ③ 動的しきい値のメトリック アラート（Requests の合計、感度 中、4 回中 2 回の違反で発火）
az monitor metrics alert create -g $RG -n alert-at-dynamic --scopes $APP_ID \
  --condition "total Requests > dynamic medium 2 of 4" \
  --window-size 5m --evaluation-frequency 5m --severity 3 \
  --action $AG_ID --description "dynamic threshold demo" -o none

# ④ 比べる用の静的しきい値のメトリック アラート（5 分で 20 件を超えたら）
az monitor metrics alert create -g $RG -n alert-at-static --scopes $APP_ID \
  --condition "total Requests > 20" \
  --window-size 5m --evaluation-frequency 1m --severity 3 \
  --action $AG_ID --description "static threshold demo" -o none

az monitor metrics alert list -g $RG --query "[].{name:name,freq:evaluationFrequency,window:windowSize,type:criteria.allOf[0].criterionType}" -o table
