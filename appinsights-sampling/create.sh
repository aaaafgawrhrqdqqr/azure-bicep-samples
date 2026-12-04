#!/usr/bin/env bash
# Log Analytics ワークスペースと、ワークスペース ベースの Application Insights を作る
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-sp-demo}
LOC=${LOC:-japanwest}
LAW=${LAW:-law-sp-demo}
APPI=${APPI:-appi-sp-demo}

az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az monitor log-analytics workspace create -g "$RG" -n "$LAW" -l "$LOC" \
  --query provisioningState -o tsv
LAW_ID=$(az monitor log-analytics workspace show -g "$RG" -n "$LAW" --query id -o tsv)

# az monitor app-insights は拡張機能なので、ARM の REST で作る
SUB=$(az account show --query id -o tsv)
az rest --method put \
  --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/components/$APPI?api-version=2020-02-02" \
  --body "{\"location\":\"$LOC\",\"kind\":\"other\",\"properties\":{\"Application_Type\":\"other\",\"WorkspaceResourceId\":\"$LAW_ID\",\"IngestionMode\":\"LogAnalytics\"}}" \
  --query "properties.provisioningState" -o tsv
