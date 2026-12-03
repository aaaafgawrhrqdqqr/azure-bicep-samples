# 0.9 MB ずつ 50 回（約 45 MB）を 20 秒おきに送り、回ごとの時刻と応答を記録する
SUB=$(az account show --query id -o tsv)
EP=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-dc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-dc?api-version=2023-03-11" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-dc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-dc?api-version=2023-03-11" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
for b in $(seq 1 50); do
  python -X utf8 gen.py $b > batch.json
  code=$(curl -s -o /dev/null -w "%{http_code}" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-AppLog?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @batch.json)
  echo "$(date -u +%H:%M:%S) batch $b: $code"
  sleep 20
done
rm batch.json; unset TOKEN
