#!/usr/bin/env bash
# 割り当ての実行レポートが出るまで 60 秒ごとに確認する。使い方: SA=<名前> ./poll.sh <割り当て名> [最大分]
RG=${RG:-rg-sa-demo}
ID=$(az storage account show -g "$RG" -n "$SA" --query id -o tsv)
for i in $(seq 1 ${2:-60}); do
  R=$(az rest --method get --url "https://management.azure.com${ID}/storageTaskAssignments/$1/reports?api-version=2023-05-01" \
    --query "value[].properties.{s:runStatusEnum,r:runResult,st:startTime,f:finishTime,t:objectsTargetedCount,o:objectsOperatedOnCount,ok:objectsSucceededCount,fail:objectFailedCount}" -o json 2>&1)
  echo "$(date -u +%T) $(echo "$R" | tr -d '\n ')"
  echo "$R" | grep -q '"Finished"' && exit 0
  sleep 60
done
