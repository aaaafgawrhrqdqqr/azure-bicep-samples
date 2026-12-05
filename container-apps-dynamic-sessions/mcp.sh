#!/bin/bash
# プールの MCP サーバー（プレビュー）を JSON-RPC で呼ぶ。RG・POOL を環境変数で渡す
export MSYS_NO_PATHCONV=1
SUB=$(az account show --query id -o tsv)
BASE="/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.App/sessionPools/$POOL"
MCP=$(az rest --method GET --uri "$BASE?api-version=2025-10-02-preview" --query properties.mcpServerSettings.mcpServerEndpoint -o tsv)
KEY=$(az rest --method POST --uri "$BASE/fetchMCPServerCredentials?api-version=2025-10-02-preview" --query apiKey -o tsv)
TMPF=$(mktemp -u ./mcpXXXX.out)
rpc() { curl -sS -o ${TMPF:-mcp.out} -w "HTTP %{http_code}\n" -X POST "$MCP" -H "Content-Type: application/json" -H "x-ms-apikey: $KEY" -d "$1"; head -c 600 ${TMPF:-mcp.out}; echo; rm -f "$TMPF"; }
rpc '{"jsonrpc":"2.0","id":"1","method":"initialize"}'
curl -sS -X POST "$MCP" -H "Content-Type: application/json" -H "x-ms-apikey: $KEY" -d '{"jsonrpc":"2.0","id":"2","method":"tools/list"}' | python -c "import json,sys;print([t['name'] for t in json.load(sys.stdin)['result']['tools']])"
OUT=$(curl -sS -X POST "$MCP" -H "Content-Type: application/json" -H "x-ms-apikey: $KEY" -d '{"jsonrpc":"2.0","id":"3","method":"tools/call","params":{"name":"launchPythonEnvironment","arguments":{}}}')
echo "$OUT" | head -c 400; echo
ENV=$(echo "$OUT" | python -c "import json,sys;print(json.load(sys.stdin)['result']['structuredContent']['environmentId'])")
rpc "{\"jsonrpc\":\"2.0\",\"id\":\"4\",\"method\":\"tools/call\",\"params\":{\"name\":\"runPythonCodeInRemoteEnvironment\",\"arguments\":{\"environmentId\":\"$ENV\",\"pythonCode\":\"import platform; print(platform.python_version(), 6*7)\"}}}"
