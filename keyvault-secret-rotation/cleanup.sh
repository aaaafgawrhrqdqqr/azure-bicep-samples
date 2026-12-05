#!/usr/bin/env bash
# 片付け：リソース グループ（システム トピックとイベント サブスクリプション、RG 内のロールの割り当ても消える）と、Key Vault の論理削除分
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az group delete -n "$RG" --yes
az keyvault purge -n "$KV" -l "$LOC"
rm -f "$STATE" func.zip
