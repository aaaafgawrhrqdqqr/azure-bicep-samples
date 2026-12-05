#!/usr/bin/env bash
# プロンプト エージェントを 2 つ作る（Foundry Agent Service、REST api-version=v1）
#  - aim-learn  : Microsoft Learn の MCP サーバーをツールに持つ（正常に動く）
#  - aim-broken : 存在しない MCP サーバーをツールに持つ（ツール呼び出しが失敗する）
# 使い方: ENDPOINT=https://<foundry>.services.ai.azure.com/api/projects/<project> bash agents.sh
set -euo pipefail
: "${ENDPOINT:?ENDPOINT を設定してください}"
MODEL="${MODEL:-gpt-4.1-nano}"
TOKEN=$(az account get-access-token --resource https://ai.azure.com --query accessToken -o tsv)

create() {
  local name=$1 url=$2
  curl -sS -X POST "$ENDPOINT/agents?api-version=v1" \
    -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
    -d '{
      "name": "'"$name"'",
      "definition": {
        "kind": "prompt",
        "model": "'"$MODEL"'",
        "instructions": "You answer questions about Azure briefly in Japanese. Always use the docs tool to look up the answer first.",
        "tools": [{
          "type": "mcp",
          "server_label": "docs",
          "server_url": "'"$url"'",
          "require_approval": "never"
        }]
      }
    }' | python -c 'import json,sys; d=json.load(sys.stdin); print(d.get("id"), d.get("error"))'
}

create aim-learn  "https://learn.microsoft.com/api/mcp"
create aim-broken "https://aim-no-such-host.invalid/mcp"
