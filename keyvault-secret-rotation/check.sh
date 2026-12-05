#!/usr/bin/env bash
# ④ バージョンの一覧（作成時刻・期限・CredentialId）と、最新の値がストレージのどちらのキーと一致するかを表示する（値そのものは出さない）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az keyvault secret list-versions --vault-name "$KV" -n "$SECRET" \
  --query "sort_by([], &attributes.created)[].[attributes.created, attributes.expires, tags.CredentialId, attributes.enabled]" -o tsv
h() { printf '%s' "$1" | sha256sum | cut -c1-12; }
CUR=$(h "$(az keyvault secret show --vault-name "$KV" -n "$SECRET" --query value -o tsv)")
for k in key1 key2; do
  V=$(h "$(az storage account keys list -n "$ST" -g "$RG" --query "[?keyName=='$k'].value | [0]" -o tsv)")
  [ "$V" = "$CUR" ] && echo "latest version == $k" || echo "latest version != $k"
done
