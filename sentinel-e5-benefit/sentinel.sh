#!/usr/bin/env bash
# ② ワークスペースで Microsoft Sentinel を有効にする（31 日間、10 GB/日までの無料試用が始まる）
#    テナントに Sentinel のワークスペースがまだないと、Defender ポータルに自動でオンボードされ、
#    このワークスペースがプライマリになり、Defender XDR コネクタが接続される（テナント全体の変更）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az rest --method put \
  --url "https://management.azure.com$WSID/providers/Microsoft.SecurityInsights/onboardingStates/default?api-version=2024-03-01" \
  --body '{"properties":{}}' --query "{name:name,id:type}" -o table
echo "有効にした時刻（UTC）: $(date -u +%FT%TZ)"
