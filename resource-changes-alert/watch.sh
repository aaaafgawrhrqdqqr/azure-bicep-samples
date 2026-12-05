#!/usr/bin/env bash
# ④ change.sh の後に実行。resourcechanges に出た時刻と、各アラートが発生した時刻を 30 秒ごとに表示する
. ./env.sh
START=$(tail -2 changes.log | head -1 | cut -d' ' -f1)
echo "変更した時刻: $START"
for i in $(seq 1 ${LOOPS:-50}); do
  RC=$(OUT=tsv graph "resourcechanges | where resourceGroup =~ '$RG'
    | extend t = todatetime(properties.changeAttributes.timestamp) | where t >= todatetime('$START')
    | summarize n = count()" | tr -d '\r')
  AL=$(az rest --method get \
    --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?api-version=2019-05-05-preview&targetResourceGroup=$RG&timeRange=1h" \
    --query "value[?properties.essentials.startDateTime>='$START'].[name, properties.essentials.startDateTime, properties.essentials.monitorCondition]" -o tsv | tr -d '\r' | sed 's/\t/ /g' | paste -sd'|')
  echo "$(date -u +%TZ) resourcechanges=$RC alerts=[$AL]"
  sleep 30
done
