#!/usr/bin/env bash
# Blob の一覧と、いちばん新しい Blob の中身を見る（Entra ID のサインインで読む。キーは使わない）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az storage blob list --account-name "$STG" -c "$CONTAINER" --auth-mode login \
  --query "sort_by([], &properties.creationTime)[].{name:name,created:properties.creationTime,size:properties.contentLength}" -o table
LAST=$(az storage blob list --account-name "$STG" -c "$CONTAINER" --auth-mode login \
  --query "sort_by([], &properties.creationTime)[-1].name" -o tsv)
[ -n "$LAST" ] && { echo "--- $LAST"; az storage blob download --account-name "$STG" -c "$CONTAINER" -n "$LAST" --auth-mode login --file .blob -o none 2>/dev/null; cat .blob; echo; rm -f .blob; }
