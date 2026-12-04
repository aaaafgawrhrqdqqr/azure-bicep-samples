#!/usr/bin/env bash
# リソース グループごと消す（App Service、正常性モデル、ロールの割り当て）
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-hm-demo}
az group delete -n "$RG" --yes
az group exists -n "$RG"
