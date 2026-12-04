#!/usr/bin/env bash
# 監視する App Service（F1、静的ページ）を作り、正常性モデルを Bicep でデプロイする
set -euo pipefail
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")"
RG=${RG:-rg-hm-demo}
APP_LOC=${APP_LOC:-japanwest}    # 監視するアプリのリージョン
HM_LOC=${HM_LOC:-japanwest}      # 正常性モデルのリージョン（日本では西日本だけ）
APP=${APP:-app-hm-$(date +%m%d%H%M)}
PLAN=${PLAN:-asp-hm-demo}

az provider register -n Microsoft.CloudHealth --wait
az group create -n "$RG" -l "$HM_LOC" --query properties.provisioningState -o tsv

# 無料の F1（Linux）に静的ページを置く
az appservice plan create -g "$RG" -n "$PLAN" -l "$APP_LOC" --sku F1 --is-linux \
  --query sku.tier -o tsv
az webapp create -g "$RG" -p "$PLAN" -n "$APP" --runtime "PHP:8.5" --query state -o tsv
# az（Windows 版）は Git Bash の /tmp を読めないので、このフォルダーに作る
printf '<!doctype html><title>%s</title><h1>%s is running</h1>\n' "$APP" "$APP" > index.html
az webapp deploy -g "$RG" -n "$APP" --src-path index.html --type static \
  --target-path index.html --async false --query "properties.status" -o tsv

# 正常性モデル、ID のロール、認証設定、エンティティ（Http4xx のシグナル）、関係
az deployment group create -g "$RG" -n hm-deploy -f main.bicep \
  -p appName="$APP" location="$HM_LOC" \
  --query "properties.{state:provisioningState,model:outputs.healthModelName.value}" -o tsv

echo "RG=$RG" > hm.env
echo "APP=$APP" >> hm.env
echo "HM=$(az deployment group show -g "$RG" -n hm-deploy --query properties.outputs.healthModelName.value -o tsv)" >> hm.env
cat hm.env
