#!/bin/bash
# ディスクの確認、マウント、再起動後の確認を run-command で行う（SSH なし）
RG=rg-ddisk-demo; VM=vm-ddisk-01
rc() { az vm run-command invoke -g $RG -n $VM --command-id RunShellScript --scripts "$1" --query "value[0].message" -o tsv; }
rc 'lsblk -o NAME,HCTL,SIZE,MOUNTPOINT | grep -i "sd"; ls -l /dev/disk/azure/scsi1/'
az vm run-command invoke -g $RG -n $VM --command-id RunShellScript --scripts @mount-in-vm.sh --query "value[0].message" -o tsv
az vm restart -g $RG -n $VM -o none
rc 'df -h /datadrive; cat /datadrive/test.txt; lsblk -o NAME,HCTL,SIZE,MOUNTPOINT | grep -i "sd"'
