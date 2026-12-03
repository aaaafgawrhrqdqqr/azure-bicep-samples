LAW=$(az monitor log-analytics workspace show -g rg-mc-demo -n law-mc --query id -o tsv)
az rest --method put --url "https://management.azure.com$LAW/tables/FoundryUsage_CL?api-version=2022-10-01" --body '{"properties":{"schema":{"name":"FoundryUsage_CL","columns":[{"name":"TimeGenerated","type":"datetime"},{"name":"Deployment","type":"string"},{"name":"MetricName","type":"string"},{"name":"StatusCode","type":"string"},{"name":"Total","type":"real"}]},"retentionInDays":30}}' --query properties.provisioningState -o tsv
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-FoundryUsage":{"columns":[{"name":"TimeGenerated","type":"datetime"},{"name":"Deployment","type":"string"},{"name":"MetricName","type":"string"},{"name":"StatusCode","type":"string"},{"name":"Total","type":"real"}]}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-FoundryUsage"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-FoundryUsage_CL"}]}}
JSON
SUB=$(az account show --query id -o tsv)
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-mc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-foundry-usage?api-version=2023-03-11" --body @dcr.json --query "{id:properties.immutableId,ep:properties.endpoints.logsIngestion}" -o tsv | sed 's/dcr-[0-9a-f]\{8\}/dcr-xxxxxxxx/'
rm dcr.json
DCR="/subscriptions/$SUB/resourceGroups/rg-mc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-foundry-usage"
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope $DCR --query roleDefinitionName -o tsv
