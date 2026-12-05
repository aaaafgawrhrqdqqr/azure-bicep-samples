#!/bin/bash
# メンテナンス構成の開始時刻をずらす（1 回限りの更新と重なって失敗した VM を、もう一度スケジュールで更新するため）
export MSYS_NO_PATHCONV=1
ID=$(az maintenance configuration show -g rg-um-demo --resource-name mc-um-weekly --query id -o tsv)
az resource update --ids "$ID" \
  --set properties.maintenanceWindow.startDateTime="2026-12-06 00:35" \
        properties.maintenanceWindow.recurEvery="1Week Sunday" \
  --query "properties.maintenanceWindow.{start:startDateTime,rec:recurEvery,dur:duration}" -o json
