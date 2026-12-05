export MSYS_NO_PATHCONV=1
# rg-tp-demo のアラート ルールから発生したアラートを一覧にする（直近 1 時間）
SUB=$(az account show --query id -o tsv)
az rest --method get --url "https://management.azure.com/subscriptions/$SUB/providers/Microsoft.AlertsManagement/alerts?api-version=2019-05-05-preview&timeRange=1h" \
  --query "value[?contains(properties.essentials.alertRule,'rg-tp-demo')].{rule:properties.essentials.alertRule, fired:properties.essentials.startDateTime}" -o tsv | sed 's#.*/scheduledqueryrules/##I' | sort
