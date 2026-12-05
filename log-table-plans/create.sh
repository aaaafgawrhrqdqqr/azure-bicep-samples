export MSYS_NO_PATHCONV=1
# ワークスペース、クエリ監査（LAQueryLogs）、3 つのプランのカスタム テーブル、1 つの DCR（3 データ フロー）を作る
RG=rg-tp-demo; WS=law-tp; DCRN=dcr-tp
az group create -n $RG -l japaneast -o none
az monitor log-analytics workspace create -g $RG -n $WS -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g $RG -n $WS --query id -o tsv)
SUB=$(az account show --query id -o tsv)
# クエリ監査をワークスペース自身に送る
az monitor diagnostic-settings create -n audit --resource $LAW --workspace $LAW --logs '[{"category":"Audit","enabled":true}]' -o none
# 同じ列で 3 つのテーブル
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Level","type":"string"},{"name":"Message","type":"string"},{"name":"Seq","type":"int"}]'
for t in TpAnalytics_CL:Analytics TpBasic_CL:Basic TpAux_CL:Auxiliary; do
  n=${t%%:*}; p=${t##*:}
  az rest --method put --url "https://management.azure.com$LAW/tables/$n?api-version=2025-07-01" \
    --body "{\"properties\":{\"plan\":\"$p\",\"schema\":{\"name\":\"$n\",\"columns\":$COLS}}}" -o none
done
sleep 60
az rest --method get --url "https://management.azure.com$LAW/tables?api-version=2025-07-01" \
  --query "value[?ends_with(name,'_CL')].{name:name,plan:properties.plan,total:properties.totalRetentionInDays,state:properties.provisioningState}" -o table
# Direct の DCR（DCE なし）で 1 つのストリームから 3 つのテーブルへ
cat > dcr.json <<JSON
{"location":"japaneast","kind":"Direct","properties":{
 "streamDeclarations":{"Custom-TpLog":{"columns":$COLS}},
 "destinations":{"logAnalytics":[{"workspaceResourceId":"$LAW","name":"law"}]},
 "dataFlows":[
  {"streams":["Custom-TpLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-TpAnalytics_CL"},
  {"streams":["Custom-TpLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-TpBasic_CL"},
  {"streams":["Custom-TpLog"],"destinations":["law"],"transformKql":"source","outputStream":"Custom-TpAux_CL"}]}}
JSON
az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/dataCollectionRules/$DCRN?api-version=2023-03-11" --body @dcr.json --query "properties.endpoints.logsIngestion" -o tsv
rm dcr.json
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id $ME --assignee-principal-type User --role "Monitoring Metrics Publisher" \
  --scope "/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/dataCollectionRules/$DCRN" -o none
