export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
LAW=$(az monitor log-analytics workspace show -g rg-rl-demo -n law-rl --query id -o tsv)
RT=$(az ad user show --id "${TARGET_UPN:?TARGET_UPN に読ませるユーザーの UPN を入れる（README を参照）}" --query id -o tsv)
COND="((!(ActionMatches{'Microsoft.OperationalInsights/workspaces/tables/data/read'})) OR (@Resource[Microsoft.OperationalInsights/workspaces/tables:name] StringEquals 'AppLog_CL' AND @Resource[Microsoft.OperationalInsights/workspaces/tables/record:Team<\$key_case_sensitive\$>] StringEquals 'A'))"
az role assignment create --assignee-object-id $RT --assignee-principal-type User --role "Log Analytics Data Reader" --scope $LAW --condition "$COND" --condition-version 2.0 --query "{cond:condition,ver:conditionVersion}" -o json
