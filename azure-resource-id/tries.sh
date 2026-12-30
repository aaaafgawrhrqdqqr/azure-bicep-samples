#!/usr/bin/env bash
export MSYS_NO_PATHCONV=1
SUB=$(az account show --query id -o tsv); m(){ sed "s/$SUB/<sub>/Ig"; }
ID=$(az network nsg show -g rg-resid-demo -n nsg-web --query id -o tsv)
SN=$(az network vnet subnet show -g rg-resid-demo --vnet-name vnet-web -n snet-app --query id -o tsv)
echo "### 1 そのままのID";            az resource show --ids "$ID" --query "{name:name,type:type}" -o tsv 2>&1 | m
echo "### 2 全部大文字";              az resource show --ids "${ID^^}" --query "{name:name,id:id}" -o tsv 2>&1 | m
echo "### 3 子リソース（サブネット）"; az resource show --ids "$SN" --query "{name:name,type:type}" -o tsv 2>&1 | m
echo "### 4 resourceGroupsのsが抜けた"; az resource show --ids "${ID/resourceGroups/resourceGroup}" 2>&1 | m | head -3
echo "### 5 GET by id（REST）";       az rest --method get --url "https://management.azure.com${ID}?api-version=2021-04-01" --query "{name:name,location:location}" -o tsv 2>&1 | m
