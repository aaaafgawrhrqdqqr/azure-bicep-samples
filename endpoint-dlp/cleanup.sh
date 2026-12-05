#!/usr/bin/env bash
# Azure 側の片付け（VM、ディスク、パブリック IP、Bastion、VNet をリソース グループごと消す）
# Microsoft 365 側（DLP ポリシー、Intune のポリシー、デバイスのレコード）は README の表の順にポータルで消す。
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-ep-demo}
az group delete -n "$RG" --yes
az group exists -n "$RG"
