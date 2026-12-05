#!/usr/bin/env bash
# ④ queries.kql の n 番目のクエリをワークスペースで実行する（例：./query.sh 1、期間を変えるなら ./query.sh 3 P31D）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
N=${1:-1}
Q=$(python - "$N" <<'PY'
import sys, re
n = int(sys.argv[1])
blocks = re.split(r'\n(?=// [①②③④⑤⑥])', open('queries.kql', encoding='utf-8').read())[1:]
print('\n'.join(l for l in blocks[n-1].splitlines() if not l.startswith('//')))
PY
)
laq "$Q" "${2:-P7D}"
