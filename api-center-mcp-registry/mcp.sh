#!/usr/bin/env bash
# Microsoft Learn MCP Server を MCP サーバーとして登録する（ポータルの「資産の登録」⇒「MCP サーバー」と同じ内容）
# apic-extension 1.1.0 の --type に mcp がないので、api-version 2024-06-01-preview の REST で作る
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-apic-demo}
APIC=${APIC:-apic-blog-1206}
ID=$(az apic show -g "$RG" -n "$APIC" --query id -o tsv)
U="https://management.azure.com$ID/workspaces/default/apis/microsoft-learn-mcp-server"
V="api-version=2024-06-01-preview"
H="Content-Type=application/json"

az rest --method put --headers "$H" --url "$U?$V" -o none --body \
  '{"properties":{"title":"Microsoft Learn MCP Server","kind":"mcp","summary":"Microsoft の公式ドキュメントを検索・取得する","description":"Microsoft Learn の公開 MCP サーバー","customProperties":{"team":"platform"}}}'
az rest --method put --headers "$H" --url "$U/versions/2025-preview?$V" -o none --body \
  '{"properties":{"title":"2025-preview","lifecycleStage":"production"}}'
az rest --method put --headers "$H" --url "$U/versions/2025-preview/definitions/default-sse?$V" -o none --body \
  '{"properties":{"title":"SSE Definition for Microsoft Learn MCP Server"}}'

# デプロイ（どの環境の、どの URL か）
az apic api deployment create -g "$RG" -n "$APIC" --api-id microsoft-learn-mcp-server --deployment-id learn \
  --title "Microsoft Learn" --environment-id /workspaces/default/environments/microsoft-learn \
  --definition-id /workspaces/default/apis/microsoft-learn-mcp-server/versions/2025-preview/definitions/default-sse \
  --server '{"runtimeUri":["https://learn.microsoft.com/api/mcp"]}' -o none

az apic api list -g "$RG" -n "$APIC" --query "[].{id:name,kind:kind}" -o table
