#!/usr/bin/env bash
# 自分のアプリに少量のリクエストを送る（30 回を 1 組、1 回ごとに 1 秒待つ。引数は組の数。1 分あたり約 50 回）
source ./env.txt
MIN=${1:-8}
for m in $(seq 1 $MIN); do
  ok=0
  for i in $(seq 1 30); do
    c=$(curl -s -o /dev/null -w '%{http_code}' "https://$APP.azurewebsites.net/?n=$m-$i"); [ "$c" = "200" ] && ok=$((ok+1))
    sleep 1
  done
  echo "$(date '+%H:%M:%S') minute $m: 200 x $ok"
done
