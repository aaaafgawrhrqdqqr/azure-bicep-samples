# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1            # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-kr-demo}
LOC=${LOC:-japaneast}
SECRET=${SECRET:-storageKey}         # ローテーションするシークレットの名前
VALIDITY_DAYS=${VALIDITY_DAYS:-60}   # 新しいバージョンの有効期間（日）。期限の 30 日前に次のローテーション
FUNC_NAME=AKVStorageRotation         # function_app.py の関数名
STATE=.state                         # 作ったリソースの名前を残す（ID・秘密は入れない）
if [ -f "$STATE" ]; then . "./$STATE"; fi
