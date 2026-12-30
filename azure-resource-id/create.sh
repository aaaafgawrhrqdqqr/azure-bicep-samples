#!/usr/bin/env bash
# リソースIDの検証用：VNet・サブネット・NSG・ロック（どれも無料）
set -e
export MSYS_NO_PATHCONV=1
RG=rg-resid-demo; L=japaneast
az group create -n $RG -l $L --tags expires=2026-12-31 purpose=resource-id-test -o none
az network nsg create -g $RG -n nsg-web -o none
az network vnet create -g $RG -n vnet-web --address-prefixes 10.20.0.0/16 --subnet-name snet-app --subnet-prefixes 10.20.1.0/24 -o none
az lock create -n lock-nsg --lock-type CanNotDelete -g $RG --resource-name nsg-web --resource-type Microsoft.Network/networkSecurityGroups -o none
echo created
