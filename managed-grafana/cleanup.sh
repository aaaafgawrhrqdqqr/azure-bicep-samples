#!/usr/bin/env bash
# 片付け：リソース グループを消す（Grafana は時間課金なので、確かめたらすぐ消す）。RG 内のロールの割り当ても一緒に消える
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az group delete -n "$RG" --yes
# RG の外に残るものがないか（このワークスペースの ID に付けたロールは RG とワークスペースのスコープだけ）
az role assignment list --all --query "[?contains(scope, '$RG')].{role:roleDefinitionName, scope:scope}" -o table
rm -f "$STATE" dashboard.out.json ds.out.json
