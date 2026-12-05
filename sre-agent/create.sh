#!/usr/bin/env bash
# 題材：App Service（Linux B1、Python）と、HTTP 5xx のメトリック アラートを作る
set -euo pipefail
cd "$(dirname "$0")"; source ./env.sh

az group create -n "$RG" -l "$LOC" -o none
az appservice plan create -g "$RG" -n "$PLAN" --is-linux --sku B1 -o none
az webapp create -g "$RG" -p "$PLAN" -n "$APP" --runtime "PYTHON:3.12" -o none
# 初期状態の応答（起動直後は 503 のことがある。数分で 200 になる）
echo "initial: $(curl -s -o /dev/null -w '%{http_code}' --max-time 120 "https://$APP.azurewebsites.net/" || true)"

# HTTP 5xx が 5 分で 5 回を超えたら Sev2（1 分ごとに評価）。アクション グループは付けない
APP_ID=$(az webapp show -g "$RG" -n "$APP" --query id -o tsv)
az monitor metrics alert create -g "$RG" -n "$ALERT" --scopes "$APP_ID" \
  --condition "total Http5xx > 5" --window-size 5m --evaluation-frequency 1m \
  --severity 2 --description "HTTP 5xx が増えた" -o none
echo "作成完了: $APP"
