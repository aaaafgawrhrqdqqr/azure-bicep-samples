export MSYS_NO_PATHCONV=1
# レプリケーションの有効化で作られたワークスペースの DCE（kind SystemManaged）を探し、DCR dcr-wr を関連付ける
SUB=$(az account show --query id -o tsv)
LAW=$(az monitor log-analytics workspace show -g rg-wr-demo -n law-wr --query id -o tsv)
DCE=$(az resource list -g rg-wr-demo --resource-type Microsoft.Insights/dataCollectionEndpoints --query "[0].id" -o tsv)
az rest --method get --url "https://management.azure.com$DCE?api-version=2023-03-11" --query "{kind:kind, owner:properties.metadata.provisionedByResourceId, failover:properties.failoverConfiguration}" -o json | sed "s#$LAW#<law-wr の ID>#"
DCR="https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-wr-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-wr?api-version=2023-03-11"
az rest --method get --url "$DCR" > dcr.json
python -X utf8 -c "
import json,sys
d=json.load(open('dcr.json',encoding='utf-8'))
d['properties']['dataCollectionEndpointId']=sys.argv[1]
b={'location':d['location'],'properties':d['properties']}
if d.get('kind'): b['kind']=d['kind']
json.dump(b,open('dcr.json','w',encoding='utf-8'))" "$DCE"
az rest --method put --url "$DCR" --body @dcr.json --query "{kind:kind, dce:properties.dataCollectionEndpointId}" -o json | sed -E 's#.*/dataCollectionEndpoints/#  "dce": ".../#'
rm dcr.json
