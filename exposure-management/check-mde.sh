#!/usr/bin/env bash
# ② Defender for Endpoint の API で、露出グラフの材料になるデバイスの情報を読む
#    az のトークン（user_impersonation）で読める。デバイスの名前は出さない
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
echo "== デバイス（OS、露出レベル、リスク、最後に見えた日時）"
az rest --method get --resource $MDE --url "$MDE/api/machines?\$select=osPlatform,healthStatus,exposureLevel,riskScore,lastSeen" \
  --query "value[].{os:osPlatform,health:healthStatus,exposure:exposureLevel,risk:riskScore,lastSeen:lastSeen}" -o table
echo "== 露出スコア（0〜100、低いほどよい）と構成スコア（Microsoft Secure Score for Devices）"
az rest --method get --resource $MDE --url "$MDE/api/exposureScore" --query "{exposureScore:score}" -o tsv
az rest --method get --resource $MDE --url "$MDE/api/configurationScore" --query "{configurationScore:score}" -o tsv
echo "== セキュリティの推奨事項の件数"
az rest --method get --resource $MDE --url "$MDE/api/recommendations" --query "length(value)" -o tsv
