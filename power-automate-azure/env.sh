# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1           # Git Bash でリソース ID のパスが書き換わるのを防ぐ
RG=${RG:-rg-pf-demo}
LOC=${LOC:-japaneast}
CONTAINER=${CONTAINER:-forms}
STATE=.state                          # create.sh が作ったストレージ アカウント名を残す
[ -f "$STATE" ] && . "./$STATE"
SUB=$(az account show --query id -o tsv)
ARM=https://management.azure.com
API_LA=2019-05-01

# ワークフローの定義（JSON ファイル）を読み、ロジック アプリ（従量課金）を作成・更新する
# 使い方: put_workflow <名前> <定義ファイル> <parameters の JSON> [<connections の JSON>]
put_workflow() {
  local name=$1 def=$2 params=$3 conns=${4:-null}
  python -X utf8 - "$def" "$params" "$conns" "$LOC" > .body.json <<'EOF'
import json, sys, os
d = json.load(open(sys.argv[1], encoding='utf-8'))
p = json.loads(sys.argv[2]); c = json.loads(sys.argv[3])
if c: p['$connections'] = c
print(json.dumps({'location': sys.argv[4], 'identity': {'type': 'SystemAssigned'},
                  'properties': {'state': os.environ.get('WF_STATE', 'Enabled'), 'definition': d,
                                 'parameters': {k: {'value': v} for k, v in p.items()}}}))
EOF
  az rest --method put --url "$ARM/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/$name?api-version=$API_LA" \
    --body @.body.json --query "{name:name,state:properties.state,principal:identity.principalId}" -o tsv
  rm -f .body.json
}

# 要求トリガーの呼び出し URL（署名つき）を取り出す。表示しないで変数に入れて使う
callback_url() {
  az rest --method post --url "$ARM/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Logic/workflows/$1/triggers/manual/listCallbackUrl?api-version=$API_LA" \
    --query value -o tsv
}
