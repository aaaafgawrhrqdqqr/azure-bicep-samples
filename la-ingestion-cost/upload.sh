SUB=$(az account show --query id -o tsv)
EP=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-lc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-lc?api-version=2023-03-11" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-lc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-lc?api-version=2023-03-11" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
for k in 0 1 2 3 4; do
  curl -s -o /dev/null -w "rows$k: %{http_code}\n" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-AppLog?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @rows$k.json
done
unset TOKEN
