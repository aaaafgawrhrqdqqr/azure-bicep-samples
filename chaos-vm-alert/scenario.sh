#!/usr/bin/env bash
# ③ VM を止めるだけのカスタム シナリオと構成を作り、ID の権限を確かめて足りなければ付ける
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az chaos scenario create -g "$RG" --workspace-name "$WS" -n "$SC" \
  --description "Shut down VMs to test monitoring alerts" \
  --actions @actions.json --parameters @parameters.json --query name -o tsv
az chaos scenario config create -g "$RG" --workspace-name "$WS" --scenario-name "$SC" -n "$CF" \
  --parameters "[{key:duration,value:PT3M}]" --query name -o tsv
az chaos scenario config validate -g "$RG" --workspace-name "$WS" --scenario-name "$SC" -n "$CF" -o json | tee validate.log
az chaos scenario config fix-permissions -g "$RG" --workspace-name "$WS" --scenario-name "$SC" -n "$CF" -o json | tee fix.log
