#!/usr/bin/env bash
# 片付け：SRE Agent は sre.azure.com の［設定］⇒［全般］⇒「SRE エージェントの削除」で先に削除しておく
# （停止では常時稼働の課金が止まらない）
set -euo pipefail
cd "$(dirname "$0")"; source ./env.sh
SUB=$(az account show --query id -o tsv)

# エージェントが残っていないか
az resource list --resource-type Microsoft.App/agents --query "[].{name:name,rg:resourceGroup}" -o tsv

# Azure Monitor を接続すると、エージェントの ID にサブスクリプション全体の「監視共同作成者」が付く。
# RG を消しても残るので、ID があるうちに外す
for p in $(az identity list -g "$RG" --query "[?starts_with(name,'sre-')].principalId" -o tsv); do
  az role assignment delete --assignee "$p" --role "Monitoring Contributor" --scope "/subscriptions/$SUB" || true
done

az group delete -n "$RG" --yes
az group exists -n "$RG"
