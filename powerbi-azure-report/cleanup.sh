#!/usr/bin/env bash
# 片付け：エクスポート（サブスクリプションの設定）と rg-pb-demo を消す。Power BI 側の項目は Power BI の画面で消す
set -uo pipefail
cd "$(dirname "$0")"; . ./env.sh
az rest --method delete --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.CostManagement/exports/$EXPORT?api-version=$API_EXPORT" -o none && echo "export deleted"
az group delete -n "$RG" --yes --no-wait && echo "rg delete started"
rm -f .state
