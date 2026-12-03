export MSYS_NO_PATHCONV=1
az group create -n rg-le-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-le-demo -n law-le -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g rg-le-demo -n law-le --query id -o tsv)
SUB=$(az account show --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Level","type":"string"},{"name":"Message","type":"string"},{"name":"Payload","type":"string"}]'
az rest --method put --url "https://management.azure.com$LAW/tables/AppExp_CL?api-version=2022-10-01" --body "{\"properties\":{\"plan\":\"Analytics\",\"schema\":{\"name\":\"AppExp_CL\",\"columns\":$COLS}}}" -o none
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-AppLog":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-AppLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-AppExp_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-le-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-le?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/rg-le-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-le" -o none
az storage account create -g rg-le-demo -n "${SA:?SA にストレージ アカウント名を入れてから実行する}" -l japaneast --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 --allow-blob-public-access false --query provisioningState -o tsv
