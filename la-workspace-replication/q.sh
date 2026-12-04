# クエリを実行する。$2 に primary か secondary を付けると、そのリージョンのワークスペースに問い合わせる
WS=$(az monitor log-analytics workspace show -g rg-wr-demo -n law-wr --query customerId -o tsv)
Q=$(python -X utf8 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1]))" "$1")
URL="https://api.loganalytics.azure.com/v1/workspaces/$WS/query?query=$Q&timespan=P1D"
[ -n "$2" ] && URL="$URL&overrideWorkspaceRegion=$2"
az rest --method get --url "$URL" --resource https://api.loganalytics.io --query "tables[0].rows" -o tsv
