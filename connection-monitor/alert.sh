#!/usr/bin/env bash
# ③ メトリック アラートを 2 つ作る（どちらも 1 分ごとに評価、1 分の期間）
#    ChecksFailedPercent（失敗したチェックの割合）と TestResult（0 不確定・1 合格・2 警告・3 失敗）
set -e; . ./env.sh
az monitor metrics alert create -g "$RG" -n mal-cn-checksfailed --scopes "$CMID" \
  --condition "avg ChecksFailedPercent > 5 where TestGroupName includes *" \
  --window-size 1m --evaluation-frequency 1m --severity 2 --auto-mitigate true \
  --description "失敗したチェックの割合が 5% を超えた" --query name -o tsv
az monitor metrics alert create -g "$RG" -n mal-cn-testresult --scopes "$CMID" \
  --condition "max TestResult >= 3 where TestGroupName includes *" \
  --window-size 1m --evaluation-frequency 1m --severity 2 --auto-mitigate true \
  --description "テストの結果が失敗（3）になった" --query name -o tsv
