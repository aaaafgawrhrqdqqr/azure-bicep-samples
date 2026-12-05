#!/usr/bin/env bash
# 検証用の Windows 11 VM と Bastion を作る。
# 3 本の記事（endpoint-dlp / asr-rules / attack-disruption）で同じ VM を使う。
# - 管理者パスワードは乱数で作って変数にだけ置き、画面にもファイルにも出さない（誰も知らないパスワード）。
#   VM の中の操作は run-command で行う。画面を見たいときだけ、ポータルの「パスワードのリセット」で決め直して Bastion で入る。
# - AADLoginForWindows の mdmId に Intune のアプリ ID を入れると、Entra 参加と同時に Intune に登録される（会社所有、ユーザーなし）。
# - VM に RDP の受信規則は作らない（NSG は既定の規則だけ）。入るのは Bastion から。
# - 送信はパブリック IP（Standard）で明示的に出す。受信は NSG で止まる。
set -euo pipefail
export MSYS_NO_PATHCONV=1

RG=${RG:-rg-ep-demo}
LOC=${LOC:-japaneast}
VNET=vnet-ep
SUBNET=snet-vm
VM=${VM:-vm-ep-win11}
COMPUTER=${COMPUTER:-epwin11}
SIZE=${SIZE:-Standard_B2s}
IMAGE=MicrosoftWindowsDesktop:windows-11:win11-25h2-ent:latest

az group create -n "$RG" -l "$LOC" --tags purpose=blog-ep -o none
az network vnet create -g "$RG" -n "$VNET" --address-prefixes 10.130.0.0/16 \
  --subnet-name "$SUBNET" --subnet-prefixes 10.130.1.0/24 -o none
az network nsg create -g "$RG" -n nsg-ep-vm -o none
az network vnet subnet update -g "$RG" --vnet-name "$VNET" -n "$SUBNET" --nsg nsg-ep-vm -o none

# 乱数のパスワード（記号・大小英字・数字を含む 24 文字）。表示しない。
PW="$(openssl rand -base64 18 | tr -d '\n')Aa1!"

# Windows 11 Enterprise は Microsoft 365 E5 の権利で --license-type Windows_Client を使う（Windows のライセンス料が乗らない）
az vm create -g "$RG" -n "$VM" --computer-name "$COMPUTER" --image "$IMAGE" --size "$SIZE" \
  --license-type Windows_Client --admin-username epadmin --admin-password "$PW" \
  --vnet-name "$VNET" --subnet "$SUBNET" --nsg "" --public-ip-sku Standard \
  --os-disk-size-gb 128 --storage-sku StandardSSD_LRS \
  --assign-identity --only-show-errors -o none
unset PW

# Microsoft Entra 参加と Intune への登録（システム割り当てマネージド ID が前提）
# mdmId の 0000000a-0000-0000-c000-000000000000 は Microsoft Intune のアプリ ID  # allow-guid
az vm extension set -g "$RG" --vm-name "$VM" --publisher Microsoft.Azure.ActiveDirectory \
  --name AADLoginForWindows --settings '{"mdmId":"0000000a-0000-0000-c000-000000000000"}' -o none  # allow-guid

# Bastion（VM の中の画面を見るときだけ使う。使い終わったら消してよい）
# 検証では Developer（無料）が接続のたびに "HTTP request timed out" になったため、Basic を使った。
# Developer を試すなら BASTION_SKU=Developer（AzureBastionSubnet とパブリック IP は作らない）。
BASTION_SKU=${BASTION_SKU:-Basic}
if [ "$BASTION_SKU" = "Developer" ]; then
  az network bastion create -g "$RG" -n bas-ep --vnet-name "$VNET" --sku Developer -l "$LOC" -o none
else
  az network vnet subnet create -g "$RG" --vnet-name "$VNET" -n AzureBastionSubnet --address-prefixes 10.130.2.0/26 -o none
  az network public-ip create -g "$RG" -n pip-bas-ep --sku Standard -o none
  az network bastion create -g "$RG" -n bas-ep-basic --vnet-name "$VNET" --public-ip-address pip-bas-ep \
    --sku "$BASTION_SKU" -l "$LOC" -o none
fi

az vm show -g "$RG" -n "$VM" -d --query "{vm:name,size:hardwareProfile.vmSize,state:powerState}" -o table
