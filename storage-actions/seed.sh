#!/usr/bin/env bash
# テスト用の Blob を置く（container: data）。batch=1 で 36 個、batch=2 で後から 4 個。
# 使い方: SA=<ストレージ アカウント名> ./seed.sh 1 ; (数分待つ) ; SA=... ./seed.sh 2
set -euo pipefail
RG=${RG:-rg-sa-demo}
KEY=$(az storage account keys list -g "$RG" -n "$SA" --query "[0].value" -o tsv)
W=$(mktemp -d)
put() { # put <name> <tags> <size>
  head -c "$3" /dev/urandom > "$W/f"
  az storage blob upload --account-name "$SA" --account-key "$KEY" -c data -n "$1" -f "$W/f" \
    --tags $2 --overwrite --only-show-errors -o none
  echo "$1 ($2)"
}
if [ "$1" = 1 ]; then
  az storage container create --account-name "$SA" --account-key "$KEY" -n data -o none
  az storage container create --account-name "$SA" --account-key "$KEY" -n reports -o none
  for i in 01 02 03 04 05 06; do put "logs/2026/app-$i.log" "env=prod" 2048; done
  for i in 07 08 09 10; do put "logs/2026/app-$i.log" "env=dev" 2048; done
  for i in 01 02 03; do put "logs/keep/audit-$i.log" "env=dev" 2048; done
  for i in 01 02 03 04 05 06 07 08; do put "reports/r-$i.csv" "env=prod" 4096; done
  for i in 01 02 03 04 05 06 07 08; do put "images/p-$i.png" "env=dev" 204800; done
  for i in 01 02 03 04 05 06 07; do put "tmp/t-$i.tmp" "env=dev" 512; done
else
  for i in 11 12; do put "logs/2026/app-$i.log" "env=dev" 2048; done
  put "logs/keep/audit-04.log" "env=dev" 2048
  put "tmp/t-08.tmp" "env=dev" 512
fi
rm -rf "$W"
