az network vnet subnet update -g rg-wafi-demo --vnet-name vnet-wafi -n snet-agw-priv --delegations Microsoft.Network/applicationGateways --query "delegations[0].serviceName" -o tsv
