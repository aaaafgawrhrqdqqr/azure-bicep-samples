LAW=$(az monitor log-analytics workspace show -g rg-lc-demo -n law-lc --query id -o tsv)
SUB=$(az account show --query id -o tsv)
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-AppLog":{"columns":[{"name":"TimeGenerated","type":"datetime"},{"name":"Level","type":"string"},{"name":"Message","type":"string"},{"name":"Payload","type":"string"}]}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[
  {"streams":["Custom-AppLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-AppRaw_CL"},
  {"streams":["Custom-AppLog"],"destinations":["law"],"transformKql":"source | where Level != 'Debug' | project-away Payload","outputStream":"Custom-AppSlim_CL"},
  {"streams":["Custom-AppLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-AppBasic_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-lc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-lc?api-version=2023-03-11" --body @dcr.json --query "{s:properties.provisioningState,ep:properties.endpoints.logsIngestion}" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/rg-lc-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-lc" --query roleDefinitionName -o tsv
