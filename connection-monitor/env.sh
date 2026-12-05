# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1           # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-cn-demo}
LOC=${LOC:-japaneast}
NW=${NW:-NetworkWatcher_japaneast}   # リージョンごとに 1 つ（自動で作られる）
NWRG=${NWRG:-NetworkWatcherRG}       # 接続モニターはこの RG の Network Watcher の下にできる
CM=${CM:-cm-cn-demo}
LAW=${LAW:-law-cn-demo}
NSG=nsg-cn-demo
SUB=$(az account show --query id -o tsv)
RGID=/subscriptions/$SUB/resourceGroups/$RG
CMID=/subscriptions/$SUB/resourceGroups/$NWRG/providers/Microsoft.Network/networkWatchers/$NW/connectionMonitors/$CM
LAWID=$RGID/providers/Microsoft.OperationalInsights/workspaces/$LAW
API=2024-05-01
