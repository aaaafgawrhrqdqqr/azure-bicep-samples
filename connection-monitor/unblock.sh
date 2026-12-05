#!/usr/bin/env bash
# ⑤ ④の規則を消して元に戻す
set -e; . ./env.sh
echo "$(date -u +%FT%TZ) unblock" | tee -a changes.log
az network nsg rule delete -g "$RG" --nsg-name "$NSG" -n deny-ssh-to-b
echo "$(date -u +%FT%TZ) rule deleted" | tee -a changes.log
