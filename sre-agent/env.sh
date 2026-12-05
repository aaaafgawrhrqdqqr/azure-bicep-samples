# 共通の設定（環境変数で上書きできる）
export MSYS_NO_PATHCONV=1   # Git Bash でリソース ID が書き換わらないように
RG=${RG:-rg-sre-demo}
LOC=${LOC:-japanwest}   # 東日本は B1 のクォータが 0 のサブスクリプションがあるため西日本
PLAN=${PLAN:-asp-sre-demo}
APP=${APP:-app-sre-demo-$(az account show --query id -o tsv | md5sum | cut -c1-6)}
ALERT=${ALERT:-alert-sre-http5xx}
