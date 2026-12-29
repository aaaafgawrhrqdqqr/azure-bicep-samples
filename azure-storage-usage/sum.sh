#!/usr/bin/env bash
# コンテナーごとの BLOB の数と合計サイズ（MB）を出す
RG=rg-stusage-demo
SA=${SA_NAME:?SA_NAME を設定してください}
KEY=$(az storage account keys list -g $RG -n $SA --query "[0].value" -o tsv)
for c in $(az storage container list --account-name $SA --account-key "$KEY" --query "[].name" -o tsv 2>/dev/null); do
  now=$(az storage blob list --account-name $SA --account-key "$KEY" -c $c --query "[length(@), sum([].properties.contentLength)]" -o tsv 2>/dev/null | tr '\n' ' ')
  all=$(az storage blob list --account-name $SA --account-key "$KEY" -c $c --include d --query "[length(@), sum([].properties.contentLength)]" -o tsv 2>/dev/null | tr '\n' ' ')
  echo "$c | 今ある: $now | 削除済みを含む: $all"
done
