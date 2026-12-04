#!/usr/bin/env bash
# ② la-pf-http の要求トリガーを呼び、Blob に JSON ができるか確かめる
#    呼び出し URL（sig つき）は変数に入れるだけで表示しない
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
URL=$(callback_url la-pf-http)
echo "--- 正しい本文"
curl -s -o .resp -w "HTTP %{http_code} (%{time_total}s)\n" -X POST "$URL" \
  -H "Content-Type: application/json" -d '{"title":"test-1","comment":"from curl"}'
echo "--- title がない本文（スキーマ検証で 400 になるはず）"
curl -s -o .resp -w "HTTP %{http_code}\n" -X POST "$URL" \
  -H "Content-Type: application/json" -d '{"comment":"no title"}'
unset URL; rm -f .resp
sleep 3
./list.sh
