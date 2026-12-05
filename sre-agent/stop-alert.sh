#!/usr/bin/env bash
# アラートが 1 回発火したら、すぐ無効にする（自動調査を繰り返させない）
set -euo pipefail
cd "$(dirname "$0")"; source ./env.sh
az monitor metrics alert update -g "$RG" -n "$ALERT" --enabled false -o none
az monitor metrics alert show -g "$RG" -n "$ALERT" --query enabled -o tsv
