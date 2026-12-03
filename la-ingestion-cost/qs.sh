WS=$(az monitor log-analytics workspace show -g rg-lc-demo -n law-lc --query customerId -o tsv)
az rest --method post --url "https://api.loganalytics.io/v1/workspaces/$WS/search?timespan=P1D" --resource https://api.loganalytics.io --body "{\"query\":\"$1\"}" --query "tables[0].rows" -o tsv
