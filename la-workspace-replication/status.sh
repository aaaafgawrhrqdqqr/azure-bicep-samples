export MSYS_NO_PATHCONV=1
# law-wr のレプリケーションの状態と、ワークスペースの DCE が今どちらのリージョンを向いているかを表示する
az monitor log-analytics workspace show -g rg-wr-demo -n law-wr --query "{state:replication.provisioningState, secondary:replication.location, enabled:replication.enabled, created:replication.createdDate}" -o json
DCE=$(az resource list -g rg-wr-demo --resource-type Microsoft.Insights/dataCollectionEndpoints --query "[0].id" -o tsv)
[ -n "$DCE" ] && az rest --method get --url "https://management.azure.com$DCE?api-version=2023-03-11" --query "{dceActive:properties.failoverConfiguration.activeLocation}" -o json
