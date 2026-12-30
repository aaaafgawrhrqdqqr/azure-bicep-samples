#!/usr/bin/env bash
# 同じリソースのIDを、CLI・Resource Graph・大文字小文字を変えたIDで比べる（サブスクリプションIDは <sub> に置き換えて表示）
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-resid-demo}
SUB=$(az account show --query id -o tsv)
m(){ sed "s/$SUB/<sub>/Ig"; }
echo "## CLI"
( echo "rg     $(az group show -n $RG --query id -o tsv)"
  echo "nsg    $(az network nsg show -g $RG -n nsg-web --query id -o tsv)"
  echo "vnet   $(az network vnet show -g $RG -n vnet-web --query id -o tsv)"
  echo "subnet $(az network vnet subnet show -g $RG --vnet-name vnet-web -n snet-app --query id -o tsv)"
  echo "lock   $(az lock list -g $RG --query "[0].id" -o tsv)" ) | m
echo "## Resource Graph"
az graph query -q "resources | where resourceGroup =~ '$RG' | project id, resourceGroup" --query "data[].[id,resourceGroup]" -o tsv | m
