#!/bin/bash
# 定期評価のポリシー（組み込み、Modify）をリソース グループに割り当て、新しい Linux VM で確かめる
set -e
export MSYS_NO_PATHCONV=1  # Git Bash でパスが変換されないように
RG=rg-um-demo
SUB=$(az account show --query id -o tsv)
SCOPE=/subscriptions/$SUB/resourceGroups/$RG
# 組み込みの定義を表示名から引く
DEF=$(az policy definition list --query "[?displayName=='Configure periodic checking for missing system updates on azure virtual machines'].name | [0]" -o tsv)

# Modify の効果なので、マネージド ID が要る（定義の roleDefinitionIds は共同作成者）
az policy assignment create -n um-periodic-linux --display-name "定期評価（Linux）" \
  --scope $SCOPE --policy $DEF --params '{"osType":{"value":"Linux"}}' \
  --mi-system-assigned --location japaneast --query "{name:name, mi:identity.type}" -o json
PID=$(az policy assignment show -n um-periodic-linux --scope $SCOPE --query identity.principalId -o tsv)
az role assignment create --assignee-object-id $PID --assignee-principal-type ServicePrincipal \
  --role Contributor --scope $SCOPE --query roleDefinitionName -o tsv
