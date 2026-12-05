#!/bin/bash
# Flex 従量課金（オンデマンド／常時準備完了 1 台）と従量課金（Windows）の関数アプリを東日本に作り、同じ関数を置く
set -e
RG=rg-fx-demo; LOC=japaneast; S=${S:-$RANDOM}; ST=fxdemo$S
az group create -n $RG -l $LOC --tags purpose=blog expires=$(date -u -d '+4 hours' +%Y-%m-%dT%H:%M:%SZ) -o none
az storage account create -g $RG -n $ST -l $LOC --sku Standard_LRS --allow-blob-public-access false -o none
# Flex 従量課金（2,048 MB、オンデマンドだけ）
az functionapp create -g $RG -n fx-flex-$S --storage-account $ST --flexconsumption-location $LOC \
  --runtime node --runtime-version 22 --instance-memory 2048 --disable-app-insights -o none
# Flex 従量課金（2,048 MB、HTTP グループに常時準備完了 1 台）
az functionapp create -g $RG -n fx-ready-$S --storage-account $ST --flexconsumption-location $LOC \
  --runtime node --runtime-version 22 --instance-memory 2048 --always-ready-instances http=1 --disable-app-insights -o none
# 従量課金（Windows、Y1）
az functionapp create -g $RG -n fx-cons-$S --storage-account $ST --consumption-plan-location $LOC --os-type Windows \
  --runtime node --runtime-version 22 --functions-version 4 --disable-app-insights -o none
# 関数をデプロイ（app フォルダーで npm install してから zip にする）
for a in fx-flex-$S fx-ready-$S fx-cons-$S; do
  az functionapp deployment source config-zip -g $RG -n $a --src app.zip -o none
done
echo "{\"flex\":\"fx-flex-$S.azurewebsites.net\",\"ready\":\"fx-ready-$S.azurewebsites.net\",\"cons\":\"fx-cons-$S.azurewebsites.net\"}" > hosts.json
cat hosts.json
