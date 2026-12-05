# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1           # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-cx-demo}
LOC=${LOC:-japaneast}               # ワークスペースを作れるリージョン（東日本は対応）
VM=${VM:-vm-cx-demo}
WS=${WS:-ws-cx-demo}                # Chaos Studio ワークスペース
SC=${SC:-vm-shutdown}               # カスタム シナリオ
CF=${CF:-shutdown-3min}             # シナリオ構成
STATE=.state                          # run.sh が実行 ID を残す
[ -f "$STATE" ] && . "./$STATE"
SUB=$(az account show --query id -o tsv)
RG_ID=/subscriptions/$SUB/resourceGroups/$RG
VM_ID=$RG_ID/providers/Microsoft.Compute/virtualMachines/$VM
