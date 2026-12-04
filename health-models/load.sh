#!/usr/bin/env bash
# 正常な要求（/）と、存在しないパスへの要求（404）を送る
# 使い方: bash load.sh <1 分あたりの 404 の数> <分>
#   bash load.sh 0 5    … 404 なし（正常のまま）
#   bash load.sh 2 6    … 1 分に 2 件（しきい値 0 を超える → 低下）
#   bash load.sh 12 6   … 1 分に 12 件（しきい値 5 を超える → 異常）
set -euo pipefail
unset MSYS_NO_PATHCONV   # 付いていると curl が /dev/null に書けない（終了コード 23）
cd "$(dirname "$0")"; source hm.env
PER_MIN=${1:-12}; MINUTES=${2:-5}
URL="https://$(az webapp show -g "$RG" -n "$APP" --query defaultHostName -o tsv)"
TICKS=12   # 5 秒ごと
echo "$(date -u +%H:%M:%S) start 404/min=$PER_MIN minutes=$MINUTES"
for ((m = 1; m <= MINUTES; m++)); do
  ok=0; ng=0
  for ((t = 0; t < TICKS; t++)); do
    [ "$(curl -s -o /dev/null -w '%{http_code}' "$URL/" || true)" = 200 ] && ok=$((ok + 1))
    # 1 分の中で PER_MIN 件をなるべく均等に散らす
    if (( (t * PER_MIN) / TICKS != ((t + 1) * PER_MIN) / TICKS )); then
      n=$(( ((t + 1) * PER_MIN) / TICKS - (t * PER_MIN) / TICKS ))
      for ((k = 0; k < n; k++)); do
        code=$(curl -s -o /dev/null -w '%{http_code}' "$URL/missing-$m-$t-$k" || true)
        ng=$((ng + 1))
      done
    fi
    sleep 5
  done
  echo "$(date -u +%H:%M:%S) minute $m: 200=$ok 404=$ng (last code ${code:-none})"
done
echo "$(date -u +%H:%M:%S) end"
