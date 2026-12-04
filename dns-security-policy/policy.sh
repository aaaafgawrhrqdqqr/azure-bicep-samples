export MSYS_NO_PATHCONV=1
# DNS セキュリティ ポリシー（DNS リゾルバー ポリシー）、ドメイン リスト 3 つ、ルール 3 つ、VNet リンク、診断設定
# 要：az extension add --name dns-resolver
RG=rg-ds-demo
LOC=japaneast
SUB=$(az account show --query id -o tsv)
P=/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Network
az dns-resolver policy create -g $RG -n dsp-ds -l $LOC --query provisioningState -o tsv
# ドメイン名は末尾に . を付ける
az dns-resolver domain-list create -g $RG -n dl-block -l $LOC --domains "[example.com.,secret.ds.internal.]" --query provisioningState -o tsv
az dns-resolver domain-list create -g $RG -n dl-allow -l $LOC --domains "[www.example.com.]" --query provisioningState -o tsv
az dns-resolver domain-list create -g $RG -n dl-alert -l $LOC --domains "[example.net.]" --query provisioningState -o tsv
# 優先度は数字が小さいほど先。www.example.com だけ許可（100）、example.com 全体はブロック（200）、example.net はアラート（300）
az dns-resolver policy dns-security-rule create -g $RG --policy-name dsp-ds -n rule-allow -l $LOC --priority 100 \
  --action "{action-type:Allow}" --domain-lists "[{id:$P/dnsResolverDomainLists/dl-allow}]" --rule-state Enabled --query provisioningState -o tsv
az dns-resolver policy dns-security-rule create -g $RG --policy-name dsp-ds -n rule-block -l $LOC --priority 200 \
  --action "{action-type:Block}" --domain-lists "[{id:$P/dnsResolverDomainLists/dl-block}]" --rule-state Enabled --query provisioningState -o tsv
az dns-resolver policy dns-security-rule create -g $RG --policy-name dsp-ds -n rule-alert -l $LOC --priority 300 \
  --action "{action-type:Alert}" --domain-lists "[{id:$P/dnsResolverDomainLists/dl-alert}]" --rule-state Enabled --query provisioningState -o tsv
# ログを Log Analytics へ（カテゴリは DnsResponse）
LAW=$(az monitor log-analytics workspace show -g $RG -n law-ds --query id -o tsv)
az monitor diagnostic-settings create -n diag-ds --resource $P/dnsResolverPolicies/dsp-ds --workspace $LAW \
  --logs "[{category:DnsResponse,enabled:true}]" --query name -o tsv
# 最後に VNet へリンクする（ここから適用が始まる）
date -u '+link start %H:%M:%S UTC'
az dns-resolver policy vnet-link create -g $RG --policy-name dsp-ds -n link-vnet-ds -l $LOC \
  --virtual-network "{id:$P/virtualNetworks/vnet-ds}" --query provisioningState -o tsv
date -u '+link done  %H:%M:%S UTC'
