export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
# 読ませるユーザーに、ワークスペースの Log Analytics Data Reader を割り当てる
LAW=$(az monitor log-analytics workspace show -g rg-da-demo -n law-da --query id -o tsv)
RT=$(az ad user show --id "${TARGET_UPN:?TARGET_UPN に読ませるユーザーの UPN を入れる（README を参照）}" --query id -o tsv)
az role assignment create --assignee-object-id $RT --assignee-principal-type User --role "Log Analytics Data Reader" --scope "$LAW" --query roleDefinitionName -o tsv
