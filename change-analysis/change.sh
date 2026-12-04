#!/usr/bin/env bash
# ② 設定を 3 つ変える（変更ごとに時刻を記録する）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
log() { echo "$(date -u +%FT%TZ) $1" | tee -a changes.log; }

az storage account update -g "$RG" -n "$STG" --tags env=demo owner=ch --query tags -o tsv
log "tags env=demo owner=ch"
az storage account update -g "$RG" -n "$STG" --allow-blob-public-access true --query allowBlobPublicAccess -o tsv
log "allowBlobPublicAccess true"
az storage account update -g "$RG" -n "$STG" --allow-shared-key-access false --query allowSharedKeyAccess -o tsv
log "allowSharedKeyAccess false"
