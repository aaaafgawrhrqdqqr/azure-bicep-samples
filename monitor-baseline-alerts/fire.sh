#!/usr/bin/env bash
# ⑥ アラートを発生させる
#   a) 新しいストレージにしきい値の上書きタグ（可用性 101%）を付けて修復し、要求を流して可用性のアラートを発生させる
#   b) 前からあるストレージを消して、アクティビティ ログ アラート（Storage Account Delete）を発生させる
set -euo pipefail
export MSYS_NO_PATHCONV=1
source .state
case "${1:-}" in
  tag)
    az storage account update -g $RG -n $SA_NEW --tags "_amba-Availability-threshold-Override_=101" --query tags -o json
    echo "$(date -u +%FT%TZ) tagged $SA_NEW" | tee -a created.log ;;
  traffic)
    KEY=$(az storage account keys list -g $RG -n $SA_NEW --query "[0].value" -o tsv)
    end=$(( $(date +%s) + ${2:-900} ))
    while [ $(date +%s) -lt $end ]; do
      az storage container list --account-name $SA_NEW --account-key "$KEY" --query "length(@)" -o tsv >/dev/null 2>&1 || true
      sleep 5
    done
    echo "$(date -u +%FT%TZ) traffic done" | tee -a created.log ;;
  delete)
    az storage account delete -g $RG -n $SA_OLD --yes
    echo "$(date -u +%FT%TZ) deleted $SA_OLD" | tee -a created.log ;;
  *) echo "usage: $0 tag|traffic [秒]|delete" ;;
esac
