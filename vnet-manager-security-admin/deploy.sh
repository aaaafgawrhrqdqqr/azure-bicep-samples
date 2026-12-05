#!/usr/bin/env bash
# ③ 規則のアクションを変えて（Deny / AlwaysAllow / Allow）東日本にデプロイ（コミット）する
#    使い方：./deploy.sh Deny   ※引数なしなら今の規則のままデプロイ
set -e; . ./env.sh
if [ -n "$1" ]; then
  az network manager security-admin-config rule-collection rule update -g "$RG" --network-manager-name "$NM" \
    --configuration-name "$CFG" --rule-collection-name "$RC" --rule-name "$RULE" --access "$1" \
    --query access -o tsv
fi
echo "commit start $(date -u +%T)Z" | tee -a changes.log
az network manager post-commit -g "$RG" -n "$NM" --commit-type SecurityAdmin \
  --configuration-ids "$CFGID" --target-locations "$LOC" -o none
echo "commit done  $(date -u +%T)Z ($1)" | tee -a changes.log
az network manager list-deploy-status -g "$RG" -n "$NM" --deployment-types SecurityAdmin --regions "$LOC" \
  --query "value[].{state:deploymentStatus,time:commitTime}" -o tsv
