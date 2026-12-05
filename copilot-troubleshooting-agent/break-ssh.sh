#!/usr/bin/env bash
# ② 拒否ルールを消してから、ゲストの ssh.service を止める（Connection refused になる）
set -uo pipefail
RG=${RG:-rg-ts-demo}; VM=${VM:-vm-ts-linux}
az network nsg rule delete -g "$RG" --nsg-name "${VM}NSG" -n DenySSH-Test
az vm run-command invoke -g "$RG" -n "$VM" --command-id RunShellScript \
  --scripts "systemctl stop ssh; systemctl disable ssh; systemctl is-active ssh" \
  --query "value[0].message" -o tsv
PIP=$(az vm show -g "$RG" -n "$VM" -d --query publicIps -o tsv)
ssh -o ConnectTimeout=10 azureuser@"$PIP" "echo ok"; echo "exit=$?"
