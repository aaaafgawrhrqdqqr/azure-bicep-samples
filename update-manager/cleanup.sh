#!/bin/bash
# ポリシーの割り当てとリソース グループを消す
export MSYS_NO_PATHCONV=1
SUB=$(az account show --query id -o tsv)
az policy assignment delete -n um-periodic-linux --scope /subscriptions/$SUB/resourceGroups/rg-um-demo
az group delete -n rg-um-demo --yes
