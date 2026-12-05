#!/usr/bin/env bash
# ⑦ 片付け：割り当て → イニシアティブ → ポリシー定義 → リソース グループの順に消し、残りを確かめる
export MSYS_NO_PATHCONV=1
source .state
az policy remediation list -g $RG --query "[].name" -o tsv | tr -d '\r' | xargs -r -n1 az policy remediation delete -g $RG -n
SUB=$(az account show --query id -o tsv)
for a in amba-storage amba-keymgmt; do
  p=$(az policy assignment show -g $RG -n $a --query identity.principalId -o tsv)
  az role assignment delete --assignee $p --scope /subscriptions/$SUB
  az role assignment delete --assignee $p --scope /subscriptions/$SUB/resourceGroups/$RG
done
az policy assignment delete -g $RG -n amba-storage
az policy assignment delete -g $RG -n amba-keymgmt
az policy set-definition delete -n Alerting-Storage
az policy set-definition delete -n Alerting-KeyManagement
for f in out/def-*.json; do n=$(basename "$f" .json); az policy definition delete -n "${n#def-}"; done
az group delete -n $RG --yes
# 残りの確認（すべて空・false なら OK）
az policy assignment list --query "[?contains(name,'amba')].name" -o tsv
az policy definition list --query "[?policyType=='Custom' && metadata._deployed_by_amba=='True'].name" -o tsv
az resource list --query "[?tags._deployed_by_amba].[name,resourceGroup]" -o tsv
az group exists -n $RG
