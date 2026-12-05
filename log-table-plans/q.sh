export MSYS_NO_PATHCONV=1
# ワークスペースに KQL を投げる。$1=query か search、$2=KQL、$3=期間（既定 P1D）
WSID=$(az monitor log-analytics workspace show -g rg-tp-demo -n law-tp --query customerId -o tsv)
TOKEN=$(az account get-access-token --resource https://api.loganalytics.io --query accessToken -o tsv)
BODY=$(python -X utf8 -c "import json,sys;print(json.dumps({'query':sys.argv[1]}))" "$2")
curl -s -X POST "https://api.loganalytics.io/v1/workspaces/$WSID/$1?timespan=${3:-P1D}" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -H "Prefer: include-statistics=true" --data "$BODY"
unset TOKEN
