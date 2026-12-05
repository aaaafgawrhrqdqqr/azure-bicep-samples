#!/bin/bash
# 境界のアクセス ログを Log Analytics に送り、テスト用の Blob とシークレットを入れる
export MSYS_NO_PATHCONV=1
source <(sed 's/ /\n/' env.txt)
NID=$(az network perimeter show -n nsp-demo -g rg-nsp-demo --query id -o tsv)
WID=$(az monitor log-analytics workspace show -n law-nsp-demo -g rg-nsp-demo --query id -o tsv)
az monitor diagnostic-settings create -n to-law --resource $NID --workspace $WID \
  --logs '[{"categoryGroup":"allLogs","enabled":true}]' --query name -o tsv
az storage container create --account-name $ST -n demo --auth-mode login --query created -o tsv
F=$(mktemp); echo hello > $F
az storage blob upload --account-name $ST -c demo -n hello.txt -f "$(cygpath -w $F)" --auth-mode login --overwrite --query etag -o tsv >/dev/null && echo uploaded
az keyvault secret set --vault-name $KV -n demo --value "nsp-test" --query name -o tsv
