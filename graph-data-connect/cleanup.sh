#!/usr/bin/env bash
# 片付け：リソース グループ（Key Vault の証明書 gd-app-cert とシークレット gd-app-cert-b64 も消える）、Entra アプリ（サービス プリンシパルも消える）、Key Vault の論理削除分
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
APP_ID=$(az ad app list --display-name "${APP_NAME:-gd-demo-app}" --query "[0].appId" -o tsv)
[ -n "$APP_ID" ] && az ad app delete --id "$APP_ID"
az group delete -n "$RG" --yes
az keyvault purge -n "$KV" -l "$LOC" || true
rm -f "$STATE"
echo "Microsoft 365 管理センターの Data Connect の承認と、Microsoft Graph Data Connect の登録は画面で消す"
