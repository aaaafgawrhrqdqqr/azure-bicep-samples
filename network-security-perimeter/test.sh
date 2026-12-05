#!/bin/bash
# 手元の PC から、ストレージ（Blob の一覧）と Key Vault（シークレットの取得）にアクセスする
export MSYS_NO_PATHCONV=1
source <(sed 's/ /\n/' env.txt)
mask() { sed -E 's/[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/x.x.x.x/g; s/oid=[0-9a-f-]+/oid=…/'; }
echo "== $(date -u +%H:%M:%S) UTC"
T=$(az account get-access-token --resource https://storage.azure.com --query accessToken -o tsv)
OUT=$(curl -s -w " HTTP %{http_code}" -H "Authorization: Bearer $T" -H "x-ms-version: 2023-11-03" \
  "https://$ST.blob.core.windows.net/demo?restype=container&comp=list")
echo "storage: $(echo "$OUT" | grep -oE '<Name>[^<]+</Name>|<Message>[^<]+|HTTP [0-9]+' | tr '\n' ' ')" | mask
echo "keyvault: $(az keyvault secret show --vault-name $KV -n demo --query value -o tsv 2>&1 | head -1)" | mask
