#!/usr/bin/env bash
# ③ queries.kql の n 番目のクエリを Microsoft Graph の runHuntingQuery で実行する（例：./hunt.sh 1）
#    委任のアクセス許可 ThreatHunting.Read.All が要る。az login のトークンには入っていないので、
#    そのままだと 403（Missing application scopes. API required scopes: ThreatHunting.Read.All）になる。
#    その場合は GRAPH_TOKEN に ThreatHunting.Read.All を持つトークンを入れるか、ポータルの「高度なハンティング」に貼る
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
N=${1:-1}
BODY=$(python -c '
import sys, re, json
n = int(sys.argv[1])
blocks = re.split(r"\n(?=// [①②③④⑤])", open("queries.kql", encoding="utf-8").read())[1:]
q = "\n".join(l for l in blocks[n-1].splitlines() if not l.startswith("//")).strip()
print(json.dumps({"Query": q}))
' "$N")
URL=https://graph.microsoft.com/v1.0/security/runHuntingQuery
if [ -n "${GRAPH_TOKEN:-}" ]; then
  curl -s -X POST "$URL" -H "Authorization: Bearer $GRAPH_TOKEN" -H "Content-Type: application/json" --data "$BODY" \
    | python -c 'import json,sys; d=json.load(sys.stdin); [print(r) for r in d.get("results", [d])]'
else
  az rest --method post --url "$URL" --headers "Content-Type=application/json" --body "$BODY" --query results -o table
fi
