export MSYS_NO_PATHCONV=1
# プランを切り替える。$1=テーブル、$2=プラン
LAW=$(az monitor log-analytics workspace show -g rg-tp-demo -n law-tp --query id -o tsv)
az rest --method patch --url "https://management.azure.com$LAW/tables/$1?api-version=2025-07-01" --body "{\"properties\":{\"plan\":\"$2\"}}" -o none 2>&1 | sed 's/Operation Id.*//' | cut -c1-300
az rest --method get --url "https://management.azure.com$LAW/tables/$1?api-version=2025-07-01" --query "{plan:properties.plan,total:properties.totalRetentionInDays,ret:properties.retentionInDays,state:properties.provisioningState,last:properties.lastPlanModifiedDate}" -o tsv
