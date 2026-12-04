# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1            # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-gd-demo}
LOC=${LOC:-japaneast}                # Microsoft 365 のデータの場所（日本）に対応する Azure リージョン
STATE=.state                          # 作ったリソースの名前を残す（ID・秘密は入れない）
[ -f "$STATE" ] && . "./$STATE"
SUB=$(az account show --query id -o tsv)
TENANT=$(az account show --query tenantId -o tsv)
ADF_API=2018-06-01
adf() { echo "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.DataFactory/factories/$ADF$1?api-version=$ADF_API"; }
