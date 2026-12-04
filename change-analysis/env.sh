# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1           # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-ch-demo}
LOC=${LOC:-japanwest}
STATE=.state                          # create.sh が作ったストレージ アカウント名を残す
[ -f "$STATE" ] && . "./$STATE"
SUB=$(az account show --query id -o tsv)

# Resource Graph のクエリ（az graph の拡張を使わず、REST の POST で実行する）
arg() {
  local q="$1"
  az rest --method post \
    --url "https://management.azure.com/providers/Microsoft.ResourceGraph/resources?api-version=2024-04-01" \
    --body "$(python -c 'import json,sys;print(json.dumps({"subscriptions":[sys.argv[1]],"query":sys.argv[2],"options":{"resultFormat":"objectArray"}}))' "$SUB" "$q")" \
    --query data -o "${OUT:-table}"
}
