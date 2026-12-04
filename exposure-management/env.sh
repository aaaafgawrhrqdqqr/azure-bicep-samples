#!/usr/bin/env bash
# 共通の設定。Git Bash ではパスの変換を止める
export MSYS_NO_PATHCONV=1
MDE=https://api.securitycenter.microsoft.com
# Resource Graph（az graph の拡張を使わず REST で）
arg() {
  local body
  body=$(python -c 'import json,sys; print(json.dumps({"query": sys.argv[1]}))' "$1")
  az rest --method post --url "https://management.azure.com/providers/Microsoft.ResourceGraph/resources?api-version=2022-10-01" \
    --headers "Content-Type=application/json" --body "$body" --query data -o table
}
