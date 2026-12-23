#!/bin/bash
# Entra認証だけのサーバーと、無料オファーのサーバーレスDBを作る（東日本）
set -e
RG=rg-sqlto-demo
SV=sql-sqlto-$RANDOM
echo "$SV" > server.txt
UPN=$(az ad signed-in-user show --query userPrincipalName -o tsv)
OID=$(az ad signed-in-user show --query id -o tsv)

az group create -n $RG -l japaneast --tags purpose=blog-demo
az sql server create -g $RG -n $SV -l japaneast --enable-ad-only-auth \
  --external-admin-principal-type User --external-admin-name "$UPN" --external-admin-sid "$OID"
IP=$(curl -s https://api.ipify.org)
az sql server firewall-rule create -g $RG -s $SV -n myip --start-ip-address $IP --end-ip-address $IP

# 無料オファー（月100,000 vCore秒）。上限に達したら一時停止する
# 自動一時停止の遅延は既定の60分だけ（--auto-pause-delay 15 を付けるとエラーになった）
az sql db create -g $RG -s $SV -n sqldb-to --edition GeneralPurpose --compute-model Serverless \
  --family Gen5 --capacity 2 --use-free-limit true --free-limit-exhaustion-behavior AutoPause \
  --backup-storage-redundancy Local
