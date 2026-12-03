WS=$(az monitor log-analytics workspace show -g rg-wafi-demo -n law-wafi --query customerId -o tsv)
az rest --method post --url "https://api.loganalytics.io/v1/workspaces/$WS/query" --resource https://api.loganalytics.io --body "{\"query\":\"$1\"}" --query "tables[0].rows" -o tsv
