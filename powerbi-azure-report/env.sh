# 共通の設定（source env.sh）。値は環境変数で変えられる
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-pb-demo}
LOC=${LOC:-japaneast}
LAW=${LAW:-law-pb}
CONTAINER=${CONTAINER:-costexports}
EXPORT=${EXPORT:-pb-daily-actual}
SUB=$(az account show --query id -o tsv)
[ -f .state ] && . ./.state
API_EXPORT=2025-03-01
