#!/bin/bash
# VM の中で実行する（run-command で送る）。LUN 0 のディスクをフォーマットして /datadrive にマウントし、fstab に UUID で書く
set -e
D=$(readlink -f /dev/disk/azure/scsi1/lun0)
echo "lun0 = $D"
parted $D --script mklabel gpt mkpart xfspart xfs 0% 100%
partprobe $D
sleep 2
mkfs.xfs -q ${D}1
mkdir -p /datadrive
mount ${D}1 /datadrive
U=$(blkid -s UUID -o value ${D}1)
cp /etc/fstab /etc/fstab.bak
echo "UUID=$U /datadrive xfs defaults,nofail 1 2" >> /etc/fstab
echo hello-datadisk > /datadrive/test.txt
df -h /datadrive
