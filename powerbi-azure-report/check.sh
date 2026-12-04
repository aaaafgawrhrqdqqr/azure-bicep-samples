#!/usr/bin/env bash
# ③ エクスポートの実行履歴と、ストレージに出たファイル（CSV と manifest.json）を確かめる
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az rest --method get --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.CostManagement/exports/$EXPORT/runHistory?api-version=$API_EXPORT" \
  --query "value[].{submitted:properties.submittedTime,status:properties.status,type:properties.executionType}" -o table
az storage fs file list -f "$CONTAINER" --account-name "$STG" --auth-mode login --recursive true \
  --query "[?isDirectory==null || isDirectory==\`false\`].{name:name,size:contentLength}" -o table
