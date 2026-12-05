#!/usr/bin/env bash
# ⑤ リソース グループごと消す（保存したダッシュボード Microsoft.Dashboard/dashboards も一緒に消える）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az group delete -n "$RG" --yes
az group exists -n "$RG"
rm -f "$STATE"
