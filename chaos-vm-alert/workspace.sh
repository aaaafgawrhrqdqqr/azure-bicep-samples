#!/usr/bin/env bash
# ② Chaos Studio ワークスペースを作る（スコープは RG、システム割り当て ID に閲覧者を付け、リソースを検出する）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az chaos setup -g "$RG" -n "$WS" --scopes "$RG_ID" -o none
az chaos discovered-resource list -g "$RG" --workspace-name "$WS" -o table
