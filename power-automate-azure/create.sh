#!/usr/bin/env bash
# ① ストレージ アカウント（共有キー無効）とコンテナー、要求トリガーのロジック アプリを作り、
#    ロジック アプリのマネージド ID に「ストレージ BLOB データ共同作成者」を付ける
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
STG=${STG:-stpfdemo$RANDOM}
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az storage account create -g "$RG" -n "$STG" -l "$LOC" --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false --allow-shared-key-access false \
  --query "{name:name,sharedKey:allowSharedKeyAccess,publicAccess:allowBlobPublicAccess}" -o table
echo "STG=$STG" > "$STATE"
SID=$(az storage account show -g "$RG" -n "$STG" --query id -o tsv)
# コンテナーは管理プレーン（ARM）で作る（共有キーもデータの権限もいらない）
az storage container-rm create --storage-account "$STG" -g "$RG" -n "$CONTAINER" --public-access off --query name -o tsv

# 要求トリガー → HTTP（マネージド ID）で Blob に PUT → 応答 201
OUT=$(put_workflow la-pf-http workflow-http.json "{\"storageAccount\":\"$STG\",\"container\":\"$CONTAINER\"}")
echo "$OUT"
P=$(echo "$OUT" | cut -f3)
az role assignment create --assignee-object-id "$P" --assignee-principal-type ServicePrincipal \
  --role "Storage Blob Data Contributor" --scope "$SID" -o none && echo "la-pf-http の ID: Storage Blob Data Contributor"
# 結果を確かめるため、サインインしている自分に「ストレージ BLOB データ閲覧者」
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --assignee-object-id "$ME" --assignee-principal-type User \
  --role "Storage Blob Data Reader" --scope "$SID" -o none && echo "自分: Storage Blob Data Reader"
echo "作成した時刻（UTC）: $(date -u +%FT%TZ)"
