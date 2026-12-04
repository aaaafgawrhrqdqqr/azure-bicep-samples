#!/usr/bin/env bash
# 片付け：作った条件付きアクセス ポリシーを消す
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
ID=$(cat .state)
az rest --method delete --url "$GRAPH/identity/conditionalAccess/policies/$ID"
echo "削除しました: $POLICY_NAME"
az rest --method get --url "$GRAPH/identity/conditionalAccess/policies" --query "value[].displayName" -o tsv
rm -f .state policy.json
