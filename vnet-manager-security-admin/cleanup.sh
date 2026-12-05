#!/usr/bin/env bash
# ⑦ デプロイを外してから、規則 → 規則コレクション → 構成 → グループ → ネットワーク マネージャー → RG の順に消す
set -e; . ./env.sh
az network manager post-commit -g "$RG" -n "$NM" --commit-type SecurityAdmin \
  --configuration-ids "[]" --target-locations "$LOC" -o none
az network manager security-admin-config rule-collection rule delete -g "$RG" --network-manager-name "$NM" \
  --configuration-name "$CFG" --rule-collection-name "$RC" --rule-name "$RULE" --yes
az network manager security-admin-config rule-collection delete -g "$RG" --network-manager-name "$NM" \
  --configuration-name "$CFG" --rule-collection-name "$RC" --yes
az network manager security-admin-config delete -g "$RG" --network-manager-name "$NM" \
  --configuration-name "$CFG" --yes
az network manager group delete -g "$RG" --network-manager-name "$NM" -n "$NG" --yes
az network manager delete -g "$RG" -n "$NM" --yes
az group delete -n "$RG" --yes
az network manager list --query "[].name" -o tsv   # 何も出なければ OK
