# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1           # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-vnm-demo}
LOC=${LOC:-japaneast}
NM=${NM:-vnm-demo}                  # ネットワーク マネージャー
NG=ng-demo                          # ネットワーク グループ
CFG=sac-demo                        # セキュリティ管理構成
RC=rc-demo                          # 規則コレクション
RULE=web80                          # 規則（受信 TCP 80）
NSG=nsg-vnm-b                       # vm-vnm-b のサブネットの NSG
SUB=$(az account show --query id -o tsv)
CFGID=/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Network/networkManagers/$NM/securityAdminConfigurations/$CFG
