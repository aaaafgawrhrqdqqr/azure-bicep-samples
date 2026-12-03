az group create -n rg-sj-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-sj-demo -n law-sj -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g rg-sj-demo -n law-sj --query id -o tsv)
SUB=$(az account show --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Level","type":"string"},{"name":"Message","type":"string"},{"name":"Payload","type":"string"}]'
az rest --method put --url "https://management.azure.com$LAW/tables/AppBasic_CL?api-version=2022-10-01" --body "{\"properties\":{\"plan\":\"Basic\",\"schema\":{\"name\":\"AppBasic_CL\",\"columns\":$COLS}}}" -o none
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-AppLog":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-AppLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-AppBasic_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-sj-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-sj?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/rg-sj-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-sj" -o none
