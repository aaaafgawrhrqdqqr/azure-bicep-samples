#!/usr/bin/env bash
# ③ タグを 1 つ変えて、resourcechanges に出るまでの秒数を測る（5 秒ごとに照会）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
V=${1:-$(date +%H%M%S)}
az storage account update -g "$RG" -n "$STG" --tags env=demo owner=ch run="$V" --query tags.run -o tsv >/dev/null
T0=$(date +%s); echo "変更した時刻（UTC）: $(date -u +%T)  run=$V"
while :; do
  n=$(OUT=tsv arg "resourcechanges | where resourceGroup =~ '$RG' | where tostring(properties.changes['tags.run'].newValue) == '$V' | count")
  [ "$n" -ge 1 ] && { echo "出るまで: $(( $(date +%s) - T0 )) 秒"; break; }
  [ $(( $(date +%s) - T0 )) -gt 900 ] && { echo "15 分たっても出ない"; exit 1; }
  sleep 5
done
