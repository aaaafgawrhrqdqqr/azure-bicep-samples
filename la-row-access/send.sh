# Team が A の行と B の行を 10 件ずつ送る
SUB=$(az account show --query id -o tsv)
DCR="https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-rl-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-rl?api-version=2023-03-11"
EP=$(az rest --method get --url "$DCR" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "$DCR" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
python -X utf8 -c "
import json,datetime
t=datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
print(json.dumps([{'TimeGenerated':t,'Team':c,'Message':f'team {c} log {i}'} for c in 'AB' for i in range(10)]))" > rows.json
curl -s -o /dev/null -w "%{http_code}\n" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-App?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @rows.json
rm rows.json; unset TOKEN
