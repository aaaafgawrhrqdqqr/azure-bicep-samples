#!/usr/bin/env bash
# /err に要求を送って 500 を起こす（引数は回数、既定 30。1 秒に 1 回）。送り始めと終わりの時刻を表示する
source ./env.txt
N=${1:-30}
echo "start $(date '+%H:%M:%S')"
c5=0
for i in $(seq 1 $N); do
  c=$(curl -s -o /dev/null -w '%{http_code}' "https://$APP.azurewebsites.net/err?i=$i"); [ "$c" = "500" ] && c5=$((c5+1))
  sleep 1
done
echo "end   $(date '+%H:%M:%S')  500 x $c5 / $N"
