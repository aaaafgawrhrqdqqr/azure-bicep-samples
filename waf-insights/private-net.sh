az provider register -n Microsoft.Network
az network vnet subnet create -g rg-wafi-demo --vnet-name vnet-wafi -n snet-agw-priv --address-prefixes 10.40.4.0/24 -o none
az network vnet subnet create -g rg-wafi-demo --vnet-name vnet-wafi -n snet-pe --address-prefixes 10.40.2.0/27 -o none
az network vnet subnet create -g rg-wafi-demo --vnet-name vnet-wafi -n snet-jump --address-prefixes 10.40.3.0/24 --default-outbound true -o none
