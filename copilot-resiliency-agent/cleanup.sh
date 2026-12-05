#!/bin/bash
# リソース グループを消してから、サービス グループを消す
RG=${RG:-rg-rs-demo}
SG=${SG:?サービス グループ ID を SG に入れる}
az group delete -n "$RG" --yes
az rest --method delete \
  --url "https://management.azure.com/providers/Microsoft.Management/serviceGroups/$SG?api-version=2024-02-01-preview"