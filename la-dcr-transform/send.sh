# User_CL に 3 件送る（$1 は Message に入れる印）
SUB=$(az account show --query id -o tsv)
DCR="https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-tf-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-tf?api-version=2023-03-11"
EP=$(az rest --method get --url "$DCR" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "$DCR" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
python -X utf8 -c "
import json,datetime
t=datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
u=[('alice','alice@example.com','090-0000-0001'),('bob','bob@example.com','090-0000-0002'),('carol','carol@example.org','090-0000-0003')]
print(json.dumps([{'TimeGenerated':t,'UserName':n,'Email':e,'Phone':p,'Message':'$1'} for n,e,p in u]))" > rows.json
curl -s -o /dev/null -w "%{http_code}\n" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-User?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @rows.json
rm rows.json; unset TOKEN
