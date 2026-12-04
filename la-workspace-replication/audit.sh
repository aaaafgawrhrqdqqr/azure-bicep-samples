export MSYS_NO_PATHCONV=1
# クエリがどちらのリージョンで実行されたかを LAQueryLogs で見るため、law-wr の監査ログを law-wr 自身に送る
LAW=$(az monitor log-analytics workspace show -g rg-wr-demo -n law-wr --query id -o tsv)
az monitor diagnostic-settings create -n audit-wr --resource "$LAW" --workspace "$LAW" --logs '[{"category":"Audit","enabled":true}]' --query name -o tsv
