#!/usr/bin/env bash
# リソース グループを消す
set -euo pipefail
RG=${RG:-rg-ts-demo}
az group delete -n "$RG" --yes
az group exists -n "$RG"
