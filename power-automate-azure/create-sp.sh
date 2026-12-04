#!/usr/bin/env bash
# ③ SharePoint リストの新しいアイテムを Blob に置くロジック アプリ la-pf-sp を作る
#    事前に: SITE_URL（例 https://contoso.sharepoint.com/sites/pf-demo）と LIST_ID（リストの GUID）を環境変数に入れる
#    使い方:
#      ./create-sp.sh flow    … 仮の API 接続（未承認）と、無効の状態の la-pf-sp を作る（無効なのでポーリングの課金なし）
#      （ポータル）la-pf-sp ⇒ ロジック アプリ デザイナー ⇒ トリガー ⇒「接続の変更」⇒「新しく追加」⇒ サインイン ⇒ 保存
#      ./create-sp.sh enable  … デザイナーで作った接続が Connected か確かめてから、la-pf-sp を有効にする
#    ※ ARM で作った接続をポータルの「API 接続」⇒「接続の編集」⇒「承認」で承認しようとすると、
#      保存で BadRequest（confirmConsentCode の失敗）になったため、デザイナーで接続を作る手順にしている
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
CONN=sharepointonline-pf
CID=/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Web/connections/$CONN
API=/subscriptions/$SUB/providers/Microsoft.Web/locations/$LOC/managedApis/sharepointonline
WF=$ARM/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/la-pf-sp
case "${1:-}" in
flow)
  : "${SITE_URL:?SITE_URL を入れてください}" "${LIST_ID:?LIST_ID を入れてください}"
  # ワークフローは存在する接続を指す必要があるので、仮の接続（未承認）を先に作る
  az rest --method put --url "$ARM$CID?api-version=2016-06-01" \
    --body "{\"location\":\"$LOC\",\"properties\":{\"displayName\":\"$CONN\",\"api\":{\"id\":\"$API\"}}}" \
    --query "{name:name,status:properties.overallStatus}" -o tsv
  OUT=$(WF_STATE=Disabled put_workflow la-pf-sp workflow-sp.json \
    "{\"storageAccount\":\"$STG\",\"container\":\"$CONTAINER\",\"siteUrl\":\"$SITE_URL\",\"listId\":\"$LIST_ID\"}" \
    "{\"sharepointonline\":{\"connectionId\":\"$CID\",\"connectionName\":\"$CONN\",\"id\":\"$API\"}}")
  echo "$OUT"
  P=$(echo "$OUT" | cut -f3)
  SID=$(az storage account show -g "$RG" -n "$STG" --query id -o tsv)
  az role assignment create --assignee-object-id "$P" --assignee-principal-type ServicePrincipal \
    --role "Storage Blob Data Contributor" --scope "$SID" -o none && echo "la-pf-sp の ID: Storage Blob Data Contributor"
  echo "次はポータルのデザイナーで接続を作り、保存してから ./create-sp.sh enable"
  ;;
enable)
  # la-pf-sp が今使っている接続の名前と状態を見る
  NAME=$(az rest --method get --url "$WF?api-version=$API_LA" --query "properties.parameters.\"\$connections\".value.*.connectionName | [0]" -o tsv)
  ST=$(az rest --method get --url "$ARM/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Web/connections/$NAME?api-version=2016-06-01" --query properties.overallStatus -o tsv)
  echo "接続: $NAME  $ST"
  [ "$ST" = "Connected" ] || { echo "接続がまだ Connected ではありません"; exit 1; }
  az rest --method post --url "$WF/enable?api-version=$API_LA" -o none
  echo "la-pf-sp を有効にした時刻（UTC）: $(date -u +%FT%TZ)"
  ;;
disable)
  az rest --method post --url "$WF/disable?api-version=$API_LA" -o none && echo "la-pf-sp を無効にした"
  ;;
*) echo "使い方: $0 flow | enable | disable"; exit 1 ;;
esac
