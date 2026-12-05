#!/usr/bin/env bash
# ⑥ 片付け：リソース グループごと消し、ワークスペースの ID のロール割り当てが RG の外に残っていないか確かめる
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
PID=$(az chaos workspace show -g "$RG" -n "$WS" --query identity.principalId -o tsv 2>/dev/null || true)
az group delete -n "$RG" --yes
echo "RG の有無: $(az group exists -n "$RG")"
[ -n "$PID" ] && echo "ID のロール割り当て（残り）: $(az role assignment list --all --query "length([?principalId=='$PID'])" -o tsv)"
rm -f "$STATE" ./*.log
