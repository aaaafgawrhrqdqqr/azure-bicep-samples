#!/usr/bin/env bash
# ② ストレージに Blob の書き込み・一覧・読み取りを繰り返し、メトリック（Transactions）とログ（StorageBlobLogs）を出す
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
N=${N:-20}
az storage container create -n demo --account-name "$ST" --auth-mode login --query created -o tsv
echo hello > hello.txt
for i in $(seq 1 "$N"); do
  az storage blob upload -c demo -n "file$i.txt" -f hello.txt --account-name "$ST" --auth-mode login --overwrite -o none
  az storage blob list -c demo --account-name "$ST" --auth-mode login --query "length(@)" -o tsv > /dev/null
  az storage blob download -c demo -n "file$i.txt" -f dl.txt --account-name "$ST" --auth-mode login -o none
done
# 存在しない Blob を読み、エラー（404）も 1 件出しておく
az storage blob download -c demo -n nothing.txt -f dl.txt --account-name "$ST" --auth-mode login -o none 2>/dev/null || echo "404 (expected)"
rm -f hello.txt dl.txt
echo "done: $N rounds"
