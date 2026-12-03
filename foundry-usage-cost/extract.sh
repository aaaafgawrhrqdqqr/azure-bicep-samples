# Metrics REST API でデプロイ別に取り出し、Logs Ingestion API で FoundryUsage_CL に送る
FDY_NAME=$(az cognitiveservices account list -g rg-mc-demo --query "[?starts_with(name,'fdy-mc-')].name | [0]" -o tsv)
FDY=$(az cognitiveservices account show -g rg-mc-demo -n $FDY_NAME --query id -o tsv)
U="https://management.azure.com$FDY/providers/Microsoft.Insights/metrics?api-version=2023-10-01&timespan=PT3H&interval=PT5M&aggregation=Total"
az rest --method get --url "$U&metricnames=ProcessedPromptTokens,GeneratedTokens&\$filter=ModelDeploymentName eq '*'" > tokens.json
az rest --method get --url "$U&metricnames=AzureOpenAIRequests&\$filter=ModelDeploymentName eq '*' and StatusCode eq '*'" > requests.json
python -X utf8 to-rows.py tokens.json requests.json > rows.json
echo "rows: $(python -c "import json;print(len(json.load(open('rows.json'))))")"
EP=$(az rest --method get --url "https://management.azure.com${FDY%%/providers/*}/providers/Microsoft.Insights/dataCollectionRules/dcr-foundry-usage?api-version=2023-03-11" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "https://management.azure.com${FDY%%/providers/*}/providers/Microsoft.Insights/dataCollectionRules/dcr-foundry-usage?api-version=2023-03-11" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
curl -s -o /dev/null -w "upload: %{http_code}\n" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-FoundryUsage?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @rows.json
unset TOKEN
