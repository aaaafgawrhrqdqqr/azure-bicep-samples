#!/usr/bin/env bash
# ① リソース グループと Log Analytics ワークスペースを作る（データ量の上限 0.2 GB/日）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az monitor log-analytics workspace create -g "$RG" -n "$WS" -l "$LOC" \
  --sku PerGB2018 --retention-time 30 --quota 0.2 \
  --query "{name:name,sku:sku.name,retention:retentionInDays,cap:workspaceCapping.dailyQuotaGb}" -o table
echo "作成した時刻（UTC）: $(date -u +%FT%TZ)"
