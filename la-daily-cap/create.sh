export MSYS_NO_PATHCONV=1
az group create -n rg-dc-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-dc-demo -n law-dc -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g rg-dc-demo -n law-dc --query id -o tsv)
SUB=$(az account show --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Level","type":"string"},{"name":"Message","type":"string"},{"name":"Payload","type":"string"}]'
az rest --method put --url "https://management.azure.com$LAW/tables/AppCap_CL?api-version=2022-10-01" --body "{\"properties\":{\"plan\":\"Analytics\",\"schema\":{\"name\":\"AppCap_CL\",\"columns\":$COLS}}}" -o none
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-AppLog":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-AppLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-AppCap_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-dc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-dc?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/rg-dc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-dc" -o none
