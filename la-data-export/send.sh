# 引数の回の番号ごとに 100 件ずつ送る（例：bash send.sh 1 2 3）
SUB=$(az account show --query id -o tsv)
EP=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-le-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-le?api-version=2023-03-11" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-le-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-le?api-version=2023-03-11" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
for b in "$@"; do
  python -X utf8 gen.py $b 100 > batch.json
  curl -s -o /dev/null -w "$(date -u +%H:%M:%S) batch $b: %{http_code}\n" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-AppLog?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @batch.json
done
rm -f batch.json; unset TOKEN
