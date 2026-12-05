# $1 の印のデータが 3 つのテーブルに見えるまで 10 秒ごとに数える（最大 20 分）。見えた時刻を記録する
TAG=$1; declare -A seen
for i in $(seq 1 120); do
  for t in TpAnalytics_CL TpBasic_CL TpAux_CL; do
    [ -n "${seen[$t]}" ] && continue
    n=$(bash q.sh search "$t | where Message startswith '$TAG ' | count" PT6H | python -X utf8 -c "import json,sys
try: print(json.load(sys.stdin)['tables'][0]['rows'][0][0])
except Exception: print(0)")
    [ "$n" != "0" ] && seen[$t]=1 && echo "$(date -u +%T) $t $n"
  done
  [ ${#seen[@]} = 3 ] && break; sleep 10
done
