#!/usr/bin/env bash
# ⑥ デプロイを外す（構成なしをコミットする）
set -e; . ./env.sh
echo "undeploy start $(date -u +%T)Z" | tee -a changes.log
az network manager post-commit -g "$RG" -n "$NM" --commit-type SecurityAdmin \
  --configuration-ids "[]" --target-locations "$LOC" -o none
echo "undeploy done  $(date -u +%T)Z" | tee -a changes.log
