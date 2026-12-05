export MSYS_NO_PATHCONV=1
# 同じ 100 件を 3 つのテーブルへ送る。$1 は Message に入れる印、$2 は時刻の形（us=小数 6 桁、s=秒まで）
RG=rg-tp-demo; DCRN=dcr-tp; TAG=${1:-run1}; FMT=${2:-us}
SUB=$(az account show --query id -o tsv)
DCR="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/dataCollectionRules/$DCRN?api-version=2023-03-11"
EP=$(az rest --method get --url "$DCR" --query properties.endpoints.logsIngestion -o tsv)
IMM=$(az rest --method get --url "$DCR" --query properties.immutableId -o tsv)
TOKEN=$(az account get-access-token --resource https://monitor.azure.com --query accessToken -o tsv)
python -X utf8 -c "
import json,datetime
now=datetime.datetime.now(datetime.timezone.utc)
f='%Y-%m-%dT%H:%M:%S.%fZ' if '$FMT'=='us' else '%Y-%m-%dT%H:%M:%SZ'
lv=['Info','Info','Warn','Error']
print(json.dumps([{'TimeGenerated':now.strftime(f),'Level':lv[i%4],'Message':'$TAG order '+str(1000+i)+' processed','Seq':i+1} for i in range(100)]))" > rows.json
date -u +"sent %H:%M:%S UTC"
curl -s -o /dev/null -w "%{http_code}\n" -X POST "$EP/dataCollectionRules/$IMM/streams/Custom-TpLog?api-version=2023-01-01" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" --data-binary @rows.json
rm rows.json; unset TOKEN
