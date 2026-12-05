#!/usr/bin/env bash
# 登録した API を検索・絞り込みする（管理プレーンと、データ プレーン API）
set -euo pipefail
export MSYS_NO_PATHCONV=1   # Git Bash で /workspaces/... が書き換えられないように
RG=${RG:-rg-apic-demo}
APIC=${APIC:-apic-blog-1206}
LOC=${LOC:-australiaeast}

# 管理プレーン（az）：OData のフィルター
az apic api list -g "$RG" -n "$APIC" --filter "kind eq 'rest'" --query "[].title" -o tsv
az apic api list -g "$RG" -n "$APIC" --filter "kind eq 'mcp'" --query "[].title" -o tsv

# データ プレーン：API センター ポータルや MCP レジストリが使う読み取り専用の API
BASE="https://$APIC.data.$LOC.azure-apicenter.ms/workspaces/default"
curl -sS "$BASE/apis" | head -c 600; echo
curl -sS "$BASE/v0.1/servers" | head -c 600; echo
