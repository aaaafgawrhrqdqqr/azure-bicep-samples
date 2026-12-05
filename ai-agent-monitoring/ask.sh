#!/usr/bin/env bash
# エージェントに 1 回質問する（Responses API）。状態、トークン数、所要時間、回答の先頭を表示する
# 使い方: ENDPOINT=... bash ask.sh <エージェント名> "<質問>"
set -uo pipefail
: "${ENDPOINT:?ENDPOINT を設定してください}"
AGENT=$1; Q=$2
TOKEN=$(az account get-access-token --resource https://ai.azure.com --query accessToken -o tsv)
BODY=$(python -c 'import json,sys; print(json.dumps({"agent_reference":{"type":"agent_reference","name":sys.argv[1]},"input":sys.argv[2]}, ensure_ascii=True))' "$AGENT" "$Q")
START=$(date +%s.%N)
RES=$(curl -sS -X POST "$ENDPOINT/openai/v1/responses" \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d "$BODY" -w '\n%{http_code}')
END=$(date +%s.%N)
CODE=$(printf '%s' "$RES" | tail -n1)
printf '%s' "$RES" | sed '$d' | python -X utf8 -c '
import json,sys
code, sec = sys.argv[1], sys.argv[2]
d = json.load(sys.stdin)
u = d.get("usage") or {}
text = ""
types = []
for o in d.get("output") or []:
    types.append(o.get("type"))
    for c in o.get("content") or []:
        if c.get("type") == "output_text":
            text += c.get("text", "")
err = d.get("error")
print("HTTP", code, "|", sec + "s", "| status=" + str(d.get("status")), "| in=" + str(u.get("input_tokens")), "out=" + str(u.get("output_tokens")), "| output=" + ",".join(map(str, types)))
if err: print("error:", json.dumps(err, ensure_ascii=False)[:300])
print("text:", text[:120].replace("\n", " "))
' "$CODE" "$(python -c "print(round($END-$START,1))")"
