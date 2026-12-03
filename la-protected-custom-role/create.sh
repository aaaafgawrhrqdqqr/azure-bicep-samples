export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
# ワークスペースと Analytics のカスタム テーブル 2 つ（Secret_CL と Normal_CL）、送信用の DCR を作る
az group create -n rg-cr-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-cr-demo -n law-cr -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g rg-cr-demo -n law-cr --query id -o tsv)
SUB=$(az account show --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Message","type":"string"}]'
for T in Secret_CL Normal_CL; do
  az rest --method put --url "https://management.azure.com$LAW/tables/$T?api-version=2022-10-01" --body "{\"properties\":{\"plan\":\"Analytics\",\"schema\":{\"name\":\"$T\",\"columns\":$COLS}}}" -o none
done
sleep 60
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-Secret":{"columns":$COLS},"Custom-Normal":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[{"streams":["Custom-Secret"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-Secret_CL"},
  {"streams":["Custom-Normal"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-Normal_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-cr-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-cr?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" --scope "/subscriptions/$SUB/resourceGroups/rg-cr-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-cr" -o none
