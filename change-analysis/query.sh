#!/usr/bin/env bash
# ④ queries.kql の n 番目のクエリを Resource Graph で実行する（例：./query.sh 1）
#    rg-ch-demo は RG の値に置き換える。changedBy にはメール（UPN）が出るので、共有するときは伏せる
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
N=${1:-1}
Q=$(python - "$N" "$RG" <<'PY'
import sys, re
n, rg = int(sys.argv[1]), sys.argv[2]
blocks = re.split(r'\n(?=// [①②③④⑤])', open('queries.kql', encoding='utf-8').read())[1:]
q = '\n'.join(l for l in blocks[n-1].splitlines() if not l.startswith('//'))
print(q.replace('rg-ch-demo', rg))
PY
)
arg "$Q"
