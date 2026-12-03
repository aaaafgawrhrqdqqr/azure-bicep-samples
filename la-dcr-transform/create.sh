# Git Bash（Windows）では、/subscriptions/... の引数がパスに変換されないように MSYS_NO_PATHCONV=1 を付ける
export MSYS_NO_PATHCONV=1
# ワークスペースと Analytics のカスタム テーブル User_CL、変換なし（source）の DCR を作る
az group create -n rg-tf-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-tf-demo -n law-tf -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g rg-tf-demo -n law-tf --query id -o tsv)
SUB=$(az account show --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"UserName","type":"string"},{"name":"Email","type":"string"},{"name":"Phone","type":"string"},{"name":"Message","type":"string"}]'
az rest --method put --url "https://management.azure.com$LAW/tables/User_CL?api-version=2022-10-01" --body "{\"properties\":{\"plan\":\"Analytics\",\"schema\":{\"name\":\"User_CL\",\"columns\":$COLS}}}" -o none
sleep 60
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-User":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-User"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-User_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-tf-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-tf?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/rg-tf-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-tf" -o none
