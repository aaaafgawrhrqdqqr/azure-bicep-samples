# 上限に達したあと：100 件（約 0.2 MB）を 60 秒おきに送り続ける（回の番号は 51 から）
SUB=$(az account show --query id -o tsv)
EP=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-dc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-dc?api-version=2023-03-11" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-dc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-dc?api-version=2023-03-11" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
for b in $(seq 51 130); do
  python -X utf8 gen.py $b 100 > batch.json
  code=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-AppLog?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @batch.json)
  echo "$(date -u +%H:%M:%S) batch $b: $code"
  sleep 60
done
rm batch.json; unset TOKEN
