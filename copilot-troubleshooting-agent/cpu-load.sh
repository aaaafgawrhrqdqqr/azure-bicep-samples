#!/usr/bin/env bash
# ③ SSH を戻し、ゲストで 40 分間 CPU を使い続ける。数分後に Percentage CPU を表示する
set -euo pipefail
RG=${RG:-rg-ts-demo}; VM=${VM:-vm-ts-linux}
az vm run-command invoke -g "$RG" -n "$VM" --command-id RunShellScript \
  --scripts "systemctl enable --now ssh; nohup timeout 2400 sh -c 'while :; do :; done' >/dev/null 2>&1 & sleep 2; top -bn1 | head -5" \
  --query "value[0].message" -o tsv
echo "5 分ほど待ってから次を実行: "
echo "az monitor metrics list --resource \$(az vm show -g $RG -n $VM --query id -o tsv) --metric 'Percentage CPU' --interval PT1M --offset 15m --query \"value[0].timeseries[0].data[].[timeStamp,average]\" -o tsv"
