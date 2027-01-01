#!/usr/bin/env bash
# ホストの状態（バンドルのバージョン）と関数の呼び出し。キーは画面に出さない。使い方: bash call.sh [sleep秒]
export MSYS_NO_PATHCONV=1
RG=rg-funchost-demo; APP=${APP:-funchost-demo-0101}; S=${1:-0}
H=$(az functionapp show -g $RG -n $APP --query "properties.defaultHostName" -o tsv)
MK=$(az functionapp keys list -g $RG -n $APP --query masterKey -o tsv 2>/dev/null)
echo "$(date +%T) host status:"; curl -s -m 60 "https://$H/admin/host/status?code=$MK" | python -c "import sys,json
try:
  d=json.load(sys.stdin); print(' state=',d.get('state'),'version=',d.get('version'),'bundle=',d.get('extensionBundle'),'errors=',d.get('errors'))
except Exception as e: print(' (not json)')"
echo -n "$(date +%T) hello?sleep=$S -> "; curl -s -m 300 -o fh.out -w "HTTP %{http_code} %{time_total}s " "https://$H/api/hello?sleep=$S&code=$MK"; head -c 200 fh.out; echo
