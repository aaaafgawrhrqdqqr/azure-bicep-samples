#!/usr/bin/env bash
# ① リソース グループ、VM（パブリック IP なし）、アラート 3 種を作る
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az group create -n "$RG" -l "$LOC" --query properties.provisioningState -o tsv
az vm create -g "$RG" -n "$VM" --image Ubuntu2404 --size Standard_B1s \
  --public-ip-address "" --nsg "" --admin-username azureuser --generate-ssh-keys \
  --storage-sku StandardSSD_LRS --query powerState -o tsv

# A. メトリック アラート：VM の可用性（VmAvailabilityMetric）が 1 未満
az monitor metrics alert create -g "$RG" -n alert-vm-availability --scopes "$VM_ID" \
  --condition "avg VmAvailabilityMetric < 1" --window-size 1m --evaluation-frequency 1m \
  --severity 1 --description "VM が使えない状態" --query name -o tsv

# B. アクティビティ ログ アラート：VM の電源オフ（powerOff）の操作
az monitor activity-log alert create -g "$RG" -n alert-vm-poweroff --scope "$RG_ID" \
  --condition "category=Administrative and operationName=Microsoft.Compute/virtualMachines/powerOff/action and resourceId=$VM_ID and status=Succeeded" \
  --description "VM の電源オフ操作" --query name -o tsv

# C. Resource Health アラート：VM の正常性が変わった
az monitor activity-log alert create -g "$RG" -n alert-vm-health --scope "$RG_ID" \
  --condition "category=ResourceHealth and resourceId=$VM_ID" \
  --description "VM の Resource Health の変化" --query name -o tsv
echo "作成した時刻（UTC）: $(date -u +%FT%TZ)"
