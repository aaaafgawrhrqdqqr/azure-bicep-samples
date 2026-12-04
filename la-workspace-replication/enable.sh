export MSYS_NO_PATHCONV=1
# ワークスペース law-wr のレプリケーションを西日本（japanwest）に向けて有効にし、状態が Succeeded になるまで 30 秒ごとに表示する
SUB=$(az account show --query id -o tsv)
URL="https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-wr-demo/providers/Microsoft.OperationalInsights/workspaces/law-wr?api-version=2025-07-01"
az rest --method put --url "$URL" --body '{"location":"japaneast","properties":{"replication":{"enabled":true,"location":"japanwest"}}}' --query "properties.replication" -o json
while true; do
  S=$(az rest --method get --url "$URL" --query "properties.replication.provisioningState" -o tsv)
  echo "$(date -u +%H:%M:%S) $S"
  [ "$S" = "Succeeded" ] || [ "$S" = "Failed" ] && break
  sleep 30
done
az rest --method get --url "$URL" --query "{sku:properties.sku.name, retention:properties.retentionInDays, replication:properties.replication}" -o json
