#!/usr/bin/env bash
# Azure API Center（Free プラン）を作り、環境・カスタム メタデータ・API を登録する
set -euo pipefail
export MSYS_NO_PATHCONV=1   # Git Bash で /workspaces/... が書き換えられないように
RG=${RG:-rg-apic-demo}
APIC=${APIC:-apic-blog-1206}
LOC=${LOC:-australiaeast}   # 東日本・西日本では提供されていない

# 1. API Center（既定で Free プラン）
az provider register -n Microsoft.ApiCenter --wait
az apic create -n "$APIC" -g "$RG" -l "$LOC" --query "{name:name,sku:sku.name}" -o tsv

# 作成直後にサンプルの API（swagger-petstore）が 1 つ入っている。使わないので消す
az apic api delete -g "$RG" -n "$APIC" --api-id swagger-petstore --yes -o none || true

# 2. 環境（API が動いている場所）
az apic environment create -g "$RG" -n "$APIC" --environment-id prod \
  --title "本番（公開サンプル）" --type production -o none

# 3. カスタム メタデータ（担当チーム。API の登録で必須にする）
az apic metadata create -g "$RG" -n "$APIC" --metadata-name team \
  --schema '{"type":"string","title":"担当チーム","oneOf":[{"const":"sales"},{"const":"platform"}]}' \
  --assignments '[{entity:api,required:true,deprecated:false}]' -o none

# 4. API を登録し、OpenAPI の定義を取り込む
#   ※必須のメタデータ（team）があると、az apic api register（定義ファイルから 1 回で登録）は
#     「Required properties are missing from object: team」で拒否される。先に API を作ってから定義を入れる
az apic api create -g "$RG" -n "$APIC" --api-id petstore-api --title "Petstore API" --type rest   --summary "ペットの登録と検索（公開サンプル）" --custom-properties '{"team":"sales"}' -o none
az apic api version create -g "$RG" -n "$APIC" --api-id petstore-api --version-id v1   --title "v1" --lifecycle-stage production -o none
az apic api definition create -g "$RG" -n "$APIC" --api-id petstore-api --version-id v1   --definition-id openapi --title "OpenAPI" -o none
az apic api definition import-specification -g "$RG" -n "$APIC" --api-id petstore-api   --version-id v1 --definition-id openapi --format link   --value 'https://petstore3.swagger.io/api/v3/openapi.json'   --specification '{"name":"openapi","version":"3.0.4"}' -o none
API_ID=petstore-api; VER=v1; DEF=openapi

# 5. デプロイ（どの環境の、どの URL で呼べるか）
az apic api deployment create -g "$RG" -n "$APIC" --api-id "$API_ID" --deployment-id prod \
  --title "本番" --environment-id /workspaces/default/environments/prod \
  --definition-id "/workspaces/default/apis/$API_ID/versions/$VER/definitions/$DEF" \
  --server '{"runtimeUri":["https://petstore3.swagger.io/api/v3"]}' -o none

# 6. 定義ファイルのない API も手で登録できる（設計中の API など）
az apic api create -g "$RG" -n "$APIC" --api-id orders-api --title "Orders API" --type rest \
  --summary "受注の登録と照会（設計中）" --custom-properties '{"team":"platform"}' -o none
az apic api version create -g "$RG" -n "$APIC" --api-id orders-api --version-id v1 \
  --title "v1" --lifecycle-stage design -o none

az apic api list -g "$RG" -n "$APIC" --query "[].{id:name,title:title,kind:kind,team:customProperties.team}" -o table

# 7. MCP サーバー用の環境（Microsoft Learn MCP Server の登録はポータルで行う。apic-extension 1.1.0 の --type に mcp がないため）
az apic environment create -g "$RG" -n "$APIC" --environment-id microsoft-learn \
  --title "Microsoft Learn（外部）" --type production -o none
