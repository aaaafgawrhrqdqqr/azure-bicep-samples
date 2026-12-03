export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
# tables/data/read を持つカスタム ロールを、rg-cr-demo を割り当て可能なスコープにして作る
SUB=$(az account show --query id -o tsv)
cat > role.json <<JSON
{"Name":"Protected Table Reader (demo)","Description":"Read protected Log Analytics tables with an ABAC condition",
 "Actions":["Microsoft.OperationalInsights/workspaces/read","Microsoft.OperationalInsights/workspaces/query/read"],
 "DataActions":["Microsoft.OperationalInsights/workspaces/tables/data/read"],
 "AssignableScopes":["/subscriptions/$SUB/resourceGroups/rg-cr-demo"]}
JSON
az role definition create --role-definition @role.json --query roleName -o tsv
rm role.json
