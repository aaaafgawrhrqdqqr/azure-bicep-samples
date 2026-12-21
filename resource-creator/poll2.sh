#!/bin/bash
# NSGを1つ作り、作成の完了からアクティビティ ログと変更履歴に出るまでの秒数を測る（引数：番号）
n=nsg-run$1
az network nsg create -g rg-rcrt-demo -n $n -o none
start=$(date -u +%s); echo "run$1 created $(date -u +%T)"
al=""; rc=""
while true; do
  el=$(( $(date -u +%s) - start ))
  if [ -z "$al" ]; then
    c=$(az monitor activity-log list -g rg-rcrt-demo --offset 1h --query "[?ends_with(resourceId,'/$n') && status.value=='Succeeded'] | length(@)" -o tsv 2>/dev/null)
    [ "${c:-0}" -gt 0 ] && al=$el
  fi
  if [ -z "$rc" ]; then
    c=$(az graph query -q "resourcechanges | where properties.targetResourceId endswith '/$n' and properties.changeType == 'Create' | count" --query "data[0].Count" -o tsv 2>/dev/null)
    [ "${c:-0}" -gt 0 ] && rc=$el
  fi
  [ -n "$al" ] && [ -n "$rc" ] && break
  [ $el -gt 900 ] && break
  sleep 10
done
echo "run$1 activitylog=${al}s resourcechanges=${rc}s"
