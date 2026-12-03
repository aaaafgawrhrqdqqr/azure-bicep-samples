# 2 分おきに 50 件ずつ（Debug 6 割、Info 3 割、Error 1 割）AppBasic_CL に送る
SUB=$(az account show --query id -o tsv)
EP=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-sr-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-sr?api-version=2023-03-11" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-sr-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-sr?api-version=2023-03-11" --query properties.immutableId -o tsv)
for i in $(seq 1 ${1:-23}); do
  python -X utf8 -c "
import json,random,datetime
now=datetime.datetime.now(datetime.timezone.utc)
rows=[]
for j in range(50):
    r=random.random(); lv='Debug' if r<0.6 else ('Info' if r<0.9 else 'Error')
    rows.append({'TimeGenerated':now.strftime('%Y-%m-%dT%H:%M:%SZ'),'Level':lv,'Message':'order processed','Payload':'x'*400})
json.dump(rows,open('batch.json','w'))"
  TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
  echo "$(date -u +%T) $(curl -s -o /dev/null -w '%{http_code}' -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-AppLog?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @batch.json)"
  unset TOKEN
  sleep 120
done
