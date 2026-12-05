export MSYS_NO_PATHCONV=1
# 3 つのテーブルに、ふつうのログ検索アラート（LogAlert）と単純なログ検索アラート（SimpleLogAlert）を作ってみる
RG=rg-tp-demo; SUB=$(az account show --query id -o tsv)
LAW=$(az monitor log-analytics workspace show -g $RG -n law-tp --query id -o tsv)
V=2025-01-01-preview
for t in TpAnalytics_CL TpBasic_CL TpAux_CL; do
  for k in LogAlert SimpleLogAlert; do
    if [ $k = LogAlert ]; then
      P="{\"location\":\"japaneast\",\"kind\":\"LogAlert\",\"properties\":{\"severity\":3,\"enabled\":true,\"scopes\":[\"$LAW\"],\"evaluationFrequency\":\"PT5M\",\"windowSize\":\"PT5M\",\"criteria\":{\"allOf\":[{\"query\":\"$t | where Level == 'Error'\",\"timeAggregation\":\"Count\",\"operator\":\"GreaterThan\",\"threshold\":0,\"failingPeriods\":{\"numberOfEvaluationPeriods\":1,\"minFailingPeriodsToAlert\":1}}]}}}"
    else
      P="{\"location\":\"japaneast\",\"kind\":\"SimpleLogAlert\",\"properties\":{\"severity\":3,\"enabled\":true,\"scopes\":[\"$LAW\"],\"criteria\":{\"allOf\":[{\"query\":\"$t | where Level == 'Error'\",\"minRecurrenceCount\":1}]}}}"
    fi
    echo -n "$t $k: "
    az rest --method put --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/scheduledQueryRules/ar-${t%_CL}-$k?api-version=$V" --body "$P" --query "properties.provisioningState || 'created'" -o tsv 2>&1 | sed 's/Operation Id.*//' | cut -c1-400
  done
done
