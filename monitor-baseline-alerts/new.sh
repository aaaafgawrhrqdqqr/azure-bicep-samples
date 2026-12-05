#!/usr/bin/env bash
# ③ 割り当てのあとに、新しいストレージ アカウントを作る（修復タスクなしでアラート ルールが作られるかを見る）
set -euo pipefail
export MSYS_NO_PATHCONV=1
source .state
SA_NEW=stab${SUF}new
az storage account create -g $RG -n $SA_NEW -l japaneast --sku Standard_LRS --kind StorageV2 \
  --min-tls-version TLS1_2 --allow-blob-public-access false --query provisioningState -o tsv
grep -q SA_NEW .state || echo "SA_NEW=$SA_NEW" >> .state
echo "$(date -u +%FT%TZ) created $SA_NEW" | tee -a created.log
