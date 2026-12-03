FDY_NAME=$(az cognitiveservices account list -g rg-mc-demo --query "[?starts_with(name,'fdy-mc-')].name | [0]" -o tsv)
FDY=$(az cognitiveservices account show -g rg-mc-demo -n $FDY_NAME --query id -o tsv)
LAW=$(az monitor log-analytics workspace show -g rg-mc-demo -n law-mc --query id -o tsv)
az monitor diagnostic-settings create -n diag-fdy --resource $FDY --workspace $LAW --metrics '[{"category":"AllMetrics","enabled":true}]' --logs '[{"category":"RequestResponse","enabled":true},{"category":"AzureOpenAIRequestUsage","enabled":true}]' --query "logs[].category" -o tsv
