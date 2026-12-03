export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
# カスタム ロールを、Secret_CL かつ Protected の条件付きで 読ませるユーザーに割り当てる
LAW=$(az monitor log-analytics workspace show -g rg-cr-demo -n law-cr --query id -o tsv)
RT=$(az ad user show --id "${TARGET_UPN:?TARGET_UPN に読ませるユーザーの UPN を入れる（README を参照）}" --query id -o tsv)
COND="((!(ActionMatches{'Microsoft.OperationalInsights/workspaces/tables/data/read'})) OR (@Resource[Microsoft.OperationalInsights/workspaces/tables:name] StringEquals 'Secret_CL' AND @Resource[Microsoft.OperationalInsights/workspaces/tables:protectionLevel] StringEquals 'Protected'))"
az role assignment create --assignee-object-id $RT --assignee-principal-type User \
  --role "Protected Table Reader (demo)" --scope "$LAW" \
  --condition "$COND" --condition-version 2.0 --query "{role:roleDefinitionName,cv:conditionVersion}" -o tsv
