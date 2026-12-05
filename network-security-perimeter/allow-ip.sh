#!/bin/bash
# 手元の PC のグローバル IP だけを許可する受信規則を足す
export MSYS_NO_PATHCONV=1
MYIP=$(curl -s https://api.ipify.org)
az network perimeter profile access-rule create -n allow-my-pc -g rg-nsp-demo --perimeter-name nsp-demo \
  --profile-name profile-app --direction Inbound --address-prefixes "[$MYIP/32]" --query direction -o tsv
