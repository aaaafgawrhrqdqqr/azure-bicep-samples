# Git Bash（Windows）では、/subscriptions/... の引数がパスに変換されないように MSYS_NO_PATHCONV=1 を付ける
export MSYS_NO_PATHCONV=1
# DCR の変換を、Phone を落として Email の @ より前を *** にするものに変える
SUB=$(az account show --query id -o tsv)
DCR="https://management.azure.com/subscriptions/$SUB/resourceGroups/rg-tf-demo/providers/Microsoft.Insights/dataCollectionRules/dcr-tf?api-version=2023-03-11"
az rest --method get --url "$DCR" > dcr.json
python -X utf8 -c "
import json
d=json.load(open('dcr.json',encoding='utf-8'))
d['properties']['dataFlows'][0]['transformKql']=\"source | extend Email = replace(@'^[^@]+', '***', Email) | project-away Phone\"
json.dump({'location':d['location'],'kind':d['kind'],'properties':d['properties']},open('dcr.json','w',encoding='utf-8'))"
az rest --method put --url "$DCR" --body @dcr.json --query "properties.dataFlows[0].transformKql" -o tsv
rm dcr.json
