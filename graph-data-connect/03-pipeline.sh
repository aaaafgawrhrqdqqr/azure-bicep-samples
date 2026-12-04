#!/usr/bin/env bash
# ③ Data Factory にリンクされたサービス・データセット・パイプラインを作る（REST の PUT）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
APP_ID=$(az ad app list --display-name "$APP_NAME" --query "[0].appId" -o tsv)
DAYS=${DAYS:-30}   # 何日前からのメールを取り出すか（createdDateTime で絞る）
put() { az rest --method put --url "$(adf "/$1")" --body "$(python pipeline.py "$2" "$KV" "$STG" "$APP_ID" "$TENANT" "$CERT" "$DAYS")" --query name -o tsv; }
put linkedservices/LS_KeyVault ls-kv
put linkedservices/LS_M365 ls-m365
put linkedservices/LS_Blob ls-blob
put datasets/DS_M365_Message ds-m365
put datasets/DS_Blob_Message ds-blob
put pipelines/PL_CopyMessages pl
