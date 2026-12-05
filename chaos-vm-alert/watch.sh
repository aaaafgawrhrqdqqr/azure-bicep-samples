#!/usr/bin/env bash
# ⑤ 20 秒ごとに、実行の状態、VM の電源状態、発火したアラートを表示する（Ctrl+C で止める）
set -uo pipefail
cd "$(dirname "$0")"; . ./env.sh
ALERTS="https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?targetResourceGroup=$RG&timeRange=1d&api-version=2019-05-05-preview"
while true; do
  run=$(az chaos scenario run show -g "$RG" --workspace-name "$WS" --scenario-name "$SC" \
        --run-id "$RUN_ID" --query properties.status -o tsv 2>/dev/null)
  pw=$(az vm get-instance-view -g "$RG" -n "$VM" \
        --query "instanceView.statuses[?starts_with(code,'PowerState')].displayStatus | [0]" -o tsv 2>/dev/null)
  fired=$(az rest --method get --url "$ALERTS" \
        --query "value[].[properties.essentials.alertRule, properties.essentials.monitorCondition, properties.essentials.startDateTime]" \
        -o tsv 2>/dev/null | sed 's#.*/##' | tr '\t\n' ' ;')
  echo "$(date -u +%T) run=$run vm=$pw alerts=[$fired]"
  sleep 20
done
