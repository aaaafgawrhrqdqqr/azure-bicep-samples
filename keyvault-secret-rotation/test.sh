#!/usr/bin/env bash
# ③ ストレージの key1 を、期限を明日にしたシークレットとして入れる（値は表示しない）。
#    数分〜15 分で SecretNearExpiry が届き、関数が key2 を再生成して新しいバージョンにする
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
ST_ID=$(az storage account show -n "$ST" -g "$RG" --query id -o tsv)
K1=$(az storage account keys list -n "$ST" -g "$RG" --query "[?keyName=='key1'].value | [0]" -o tsv)
EXP=$(date -u -d "+1 day" +%Y-%m-%dT%H:%M:%SZ)
az keyvault secret set --vault-name "$KV" -n "$SECRET" --value "$K1" --expires "$EXP" \
  --tags CredentialId=key1 ProviderAddress="$ST_ID" ValidityPeriodDays="$VALIDITY_DAYS" \
  --query "{version:id, created:attributes.created, expires:attributes.expires}" -o tsv | sed 's#.*/##'
unset K1
date -u +"set at %H:%M:%SZ"
