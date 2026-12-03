export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
# ワークスペースと Analytics のカスタム テーブル AppLog_CL（Team 列あり）、送信用の DCR を作る
az group create -n rg-rl-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-rl-demo -n law-rl -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g rg-rl-demo -n law-rl --query id -o tsv)
SUB=$(az account show --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Team","type":"string"},{"name":"Message","type":"string"}]'
az rest --method put --url "https://management.azure.com$LAW/tables/AppLog_CL?api-version=2022-10-01" --body "{\"properties\":{\"plan\":\"Analytics\",\"schema\":{\"name\":\"AppLog_CL\",\"columns\":$COLS}}}" -o none
sleep 60
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-App":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-App"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-AppLog_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-rl-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-rl?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/rg-rl-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-rl" -o none
