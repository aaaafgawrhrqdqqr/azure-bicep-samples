#!/bin/bash
# エージェントが作ったサービス グループを確かめる
SG=${SG:?サービス グループ ID を SG に入れる}
az rest --method get \
  --url "https://management.azure.com/providers/Microsoft.Management/serviceGroups/$SG?api-version=2024-02-01-preview" \
  --query "{name:name,state:properties.provisioningState}" -o tsv
# エージェントがメンバーを探すのに使ったクエリ（Resource Graph）
az graph query -q "resources | where resourceGroup =~ '${RG:-rg-rs-demo}' | where type in~ ('Microsoft.Compute/virtualMachines','Microsoft.Compute/disks','Microsoft.Storage/storageAccounts') | project name, type, zones, sku=tostring(sku.name)" -o table