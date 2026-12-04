#!/usr/bin/env bash
# リソース グループごと消す（ワークスペースと Application Insights も消える）
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-sp-demo}
az group delete -n "$RG" --yes
az group exists -n "$RG"
