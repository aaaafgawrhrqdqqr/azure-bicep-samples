#!/usr/bin/env bash
# ロック付きのNSGを別のRGへ移し、新旧のIDとロックのIDを比べる
export MSYS_NO_PATHCONV=1
SUB=$(az account show --query id -o tsv); m(){ sed "s/$SUB/<sub>/Ig"; }
az group create -n rg-resid2-demo -l japaneast --tags expires=2026-12-31 purpose=resource-id-test -o none
OLD=$(az network nsg show -g rg-resid-demo -n nsg-web --query id -o tsv)
echo "start $(date +%T)"; az resource move --destination-group rg-resid2-demo --ids "$OLD"; echo "end $(date +%T)"
echo "new  $(az network nsg show -g rg-resid2-demo -n nsg-web --query id -o tsv | m)"
echo "old:"; az resource show --ids "$OLD" 2>&1 | m | head -1
echo "lock $(az lock list -g rg-resid2-demo --query "[0].id" -o tsv | m)"
