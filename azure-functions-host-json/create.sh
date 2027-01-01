#!/usr/bin/env bash
# host.jsonの検証用：Flex Consumptionの関数アプリ（PowerShell 7.4）とストレージ、Application Insights
set -e
export MSYS_NO_PATHCONV=1
RG=rg-funchost-demo; L=japaneast; APP=${APP:-funchost-demo-0101}; ST=${ST:-stfunchost0101}
az group create -n $RG -l $L --tags expires=2027-01-02 purpose=functions-host-json-test -o none
az storage account create -g $RG -n $ST -l $L --sku Standard_LRS --allow-blob-public-access false -o none
az functionapp create -g $RG -n $APP --storage-account $ST --flexconsumption-location $L --runtime powershell --runtime-version 7.4 -o none
az functionapp show -g $RG -n $APP --query "{name:name,state:state,host:defaultHostName}" -o tsv
