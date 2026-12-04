export MSYS_NO_PATHCONV=1
# Demo_CL に 3 件送る（$1 は Message に入れる印）。DCR に DCE がつながっていれば DCE の、なければ DCR 自身のエンドポイントに送る
SUB=$(az account show --query id -o tsv)
DCR="https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-wr-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-wr?api-version=2023-03-11"
DCE=$(az rest --method get --url "$DCR" --query properties.dataCollectionEndpointId -o tsv)
if [ -n "$DCE" ]; then
  EP=$(az rest --method get --url "https://management.azure.com$DCE?api-version=2023-03-11" --query properties.logsIngestion.endpoint -o tsv)
else
  EP=$(az rest --method get --url "$DCR" --query properties.endpoints.logsIngestion -o tsv)
fi
IMM=$(az rest --method get --url "$DCR" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
python -X utf8 -c "
import json,datetime
t=datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
print(json.dumps([{'TimeGenerated':t,'Message':'$1-'+str(i)} for i in range(1,4)]))" > rows.json
echo "$(date -u +%H:%M:%S) $(echo $EP | sed -E 's#https://([^.]*)\..*#\1#')"
curl -s -o /dev/null -w "%{http_code}\n" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-Demo?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @rows.json
rm rows.json; unset TOKEN
