#!/usr/bin/env bash
# ② ネットワーク マネージャー・ネットワーク グループ（静的メンバー 2 つ）・セキュリティ管理構成・規則を作る
#    （まだデプロイしない。スコープはサブスクリプション。RG には絞れない）
set -e; . ./env.sh
az network manager create -g "$RG" -n "$NM" -l "$LOC" \
  --network-manager-scopes subscriptions="/subscriptions/$SUB" \
  --scope-accesses SecurityAdmin --query provisioningState -o tsv
az network manager group create -g "$RG" --network-manager-name "$NM" -n "$NG" \
  --query provisioningState -o tsv
for v in vnet-vnm-a vnet-vnm-b; do
  az network manager group static-member create -g "$RG" --network-manager-name "$NM" \
    --network-group-name "$NG" -n $v \
    --resource-id "$(az network vnet show -g "$RG" -n $v --query id -o tsv)" --query provisioningState -o tsv
done
az network manager security-admin-config create -g "$RG" --network-manager-name "$NM" \
  --configuration-name "$CFG" --query provisioningState -o tsv
NGID=$(az network manager group show -g "$RG" --network-manager-name "$NM" -n "$NG" --query id -o tsv)
az network manager security-admin-config rule-collection create -g "$RG" --network-manager-name "$NM" \
  --configuration-name "$CFG" --rule-collection-name "$RC" \
  --applies-to-groups network-group-id="$NGID" --query provisioningState -o tsv
# 受信 TCP 80 を「拒否」する規則（送信元・宛先は任意）
az network manager security-admin-config rule-collection rule create -g "$RG" --network-manager-name "$NM" \
  --configuration-name "$CFG" --rule-collection-name "$RC" --rule-name "$RULE" --kind Custom \
  --protocol Tcp --access Deny --priority 10 --direction Inbound \
  --sources address-prefix="*" address-prefix-type=IPPrefix \
  --destinations address-prefix="*" address-prefix-type=IPPrefix \
  --dest-port-ranges 80 --query provisioningState -o tsv
