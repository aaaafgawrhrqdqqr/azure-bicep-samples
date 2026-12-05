#!/bin/bash
# 信頼されたサービスの例外：ARM のデプロイが Key Vault のシークレットを参照できるか
#  Key Vault のファイアウォールは「拒否＋信頼されたサービスを許可」、テンプレートのデプロイを許可
export MSYS_NO_PATHCONV=1
source <(sed 's/ /\n/' env.txt)
if [ "$1" = setup ]; then
  az keyvault update -n $KV --default-action Deny --bypass AzureServices --enabled-for-template-deployment true \
    --query "{default:properties.networkAcls.defaultAction,bypass:properties.networkAcls.bypass,arm:properties.enabledForTemplateDeployment}" -o tsv
  exit
fi
KID=$(az keyvault show -n $KV --query id -o tsv)
P=$(mktemp --suffix=.json)
cat > $P <<J
{"secret":{"reference":{"keyVault":{"id":"$KID"},"secretName":"demo"}}}
J
echo "== $(date -u +%H:%M:%S) UTC deploy"
az deployment group create -g rg-nsp-demo -n kvref-$(date +%H%M%S) --template-file kvref.json \
  --parameters @"$(cygpath -w $P)" --query "properties.outputs.length.value" -o tsv 2>&1 | grep -v WARNING | cut -c1-300
