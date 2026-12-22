#!/bin/bash
# 使い方: case.sh <NICのIP転送 true|false> <OSのip_forward 0|1> <ラベル>
export MSYS_NO_PATHCONV=1
RG=rg-ipfw-demo; NIC=$1; OS=$2; L=$3
echo "=== $L  NIC=$NIC OS=$OS  $(date +%T)"
az network nic update -g $RG -n nic-vm-nva --ip-forwarding $NIC --query enableIPForwarding -o tsv
az vm run-command invoke -g $RG -n vm-nva --command-id RunShellScript \
  --scripts "sysctl -w net.ipv4.ip_forward=$OS" --query "value[0].message" -o tsv | grep ip_forward
# NVAで受信を見ながら、vm-aからvm-bへpingを打つ
az vm run-command invoke -g $RG -n vm-nva --command-id RunShellScript \
  --scripts "timeout 40 tcpdump -lni eth0 -c 16 icmp 2>&1 | tail -n 12" --query "value[0].message" -o tsv > nva-$L.txt &
sleep 12
az vm run-command invoke -g $RG -n vm-a --command-id RunShellScript \
  --scripts "ping -c 4 -W 2 10.81.3.4 | tail -n 3" --query "value[0].message" -o tsv > ping-$L.txt
wait
sed -n '/stdout/,/stderr/p' ping-$L.txt
sed -n '/stdout/,/stderr/p' nva-$L.txt
