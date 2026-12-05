#!/usr/bin/env bash
# 発生したアラート（Alerts Management）を、ルール名・発生時刻・状態で表示する
export MSYS_NO_PATHCONV=1
source .state
SUB=$(az account show --query id -o tsv)
az rest --method get --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?api-version=2019-05-05-preview&targetResourceGroup=$RG&timeRange=1d" \
  --query "value[].[properties.essentials.alertRule,properties.essentials.startDateTime,properties.essentials.monitorCondition,properties.essentials.severity,properties.essentials.targetResourceName]" -o tsv | sed 's#.*/##'
