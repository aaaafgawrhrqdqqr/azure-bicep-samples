export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
# 読ませるユーザーに、AppA_CL だけを読める条件付きの Log Analytics Data Reader を割り当てる
LAW=$(az monitor log-analytics workspace show -g rg-ta-demo -n law-ta --query id -o tsv)
RT=$(az ad user show --id "${TARGET_UPN:?TARGET_UPN に読ませるユーザーの UPN を入れる（README を参照）}" --query id -o tsv)
COND="((!(ActionMatches{'Microsoft.OperationalInsights/workspaces/tables/data/read'})) OR (@Resource[Microsoft.OperationalInsights/workspaces/tables:name] StringEquals 'AppA_CL'))"
az role assignment create --assignee-object-id $RT --assignee-principal-type User --role "Log Analytics Data Reader" --scope $LAW --condition "$COND" --condition-version 2.0 --query "{role:roleDefinitionName,cond:condition}" -o json
