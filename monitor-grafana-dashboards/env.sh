# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1            # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-amd-demo}
LOC=${LOC:-japaneast}
STATE=.state                         # 作ったリソースの名前を残す（ID・秘密は入れない）
if [ -f "$STATE" ]; then . "./$STATE"; fi
