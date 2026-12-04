export MSYS_NO_PATHCONV=1
# リソース グループ、ワークスペース law-wr（東日本）、カスタム テーブル Demo_CL、Logs Ingestion 用の DCR dcr-wr を作る
RG=rg-wr-demo
az group create -n $RG -l japaneast -o none
az monitor log-analytics workspace create -g $RG -n law-wr -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g $RG -n law-wr --query id -o tsv)
SUB=$(az account show --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Message","type":"string"}]'
az rest --method put --url "https://management.azure.com$LAW/tables/Demo_CL?api-version=2025-07-01" --body "{\"properties\":{\"plan\":\"Analytics\",\"schema\":{\"name\":\"Demo_CL\",\"columns\":$COLS}}}" -o none
sleep 60
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-Demo":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-Demo"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-Demo_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/dataCollectionRules/dcr-wr?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/dataCollectionRules/dcr-wr" -o none
