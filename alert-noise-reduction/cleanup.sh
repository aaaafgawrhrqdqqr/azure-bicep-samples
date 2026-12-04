#!/usr/bin/env bash
# 片付け：リソース グループごと消す（アラート ルール、アクション グループ、アラート処理ルールも RG の中）
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-at-demo}
az group delete -n $RG --yes
az group exists -n $RG
