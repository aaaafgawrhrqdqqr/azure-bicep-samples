#!/usr/bin/env bash
# 片付け：アプリ登録を削除（サービス プリンシパル・同意・アプリ ロールの割り当ても一緒に消える）→ 削除済みからも完全に消す
set -euo pipefail
az() { command az "$@" | tr -d '\r'; }  # Windows の az は行末に CR を付けるので除く
cd "$(dirname "$0")"; . ./env.sh; . "./$STATE"
for OBJ in "$HIGH_OBJ" "$LOW_OBJ"; do
  az rest --method delete --url "$G/applications/$OBJ"
  az rest --method delete --url "$G/directory/deletedItems/$OBJ"
done
rm -f "$STATE"
# 残っていないことの確認（0 行なら OK）
az rest --method get --url "$G/applications?\$filter=startswith(displayName,'ag-demo')&\$select=displayName" --query "value[].displayName" -o tsv
az rest --method get --url "$G/servicePrincipals?\$filter=startswith(displayName,'ag-demo')&\$select=displayName" --query "value[].displayName" -o tsv
