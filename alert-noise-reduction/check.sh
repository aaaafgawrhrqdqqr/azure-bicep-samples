#!/usr/bin/env bash
# 発生したアラートと、通知が抑制されたかどうかを一覧する
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-at-demo}
SUB=$(az account show --query id -o tsv)
az rest --method get \
  --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?api-version=2019-05-05-preview&targetResourceGroup=$RG&timeRange=1d" \
  --query "value[].{rule:name, fired:properties.essentials.startDateTime, condition:properties.essentials.monitorCondition, suppressed:properties.essentials.actionStatus.isSuppressed}" -o table
