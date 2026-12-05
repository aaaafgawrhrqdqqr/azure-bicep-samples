#!/usr/bin/env bash
# 障害を起こす：存在しないファイルを起動するスタートアップ コマンドに変える（よくある設定ミスの再現）
set -euo pipefail
cd "$(dirname "$0")"; source ./env.sh
az webapp config set -g "$RG" -n "$APP" --startup-file "python app_v2.py" -o none
az webapp restart -g "$RG" -n "$APP"   # 反映させるために再起動
# 起動に失敗している間は 1 回の応答に時間がかかるので、最初に 15 回まとめて送ってしきい値（5 分で 5 回超）を超えさせる
TMP=$(mktemp)
for i in $(seq 1 15); do (curl -s -o "$TMP.$i" -w "%{http_code} " --max-time 30 "https://$APP.azurewebsites.net/" || true) & done; wait; echo
# そのあと 5xx を出し続ける（10 秒ごとに 60 回、約 10 分）
for i in $(seq 1 60); do
  code=$(curl -s -o "$TMP" -w "%{http_code}" --max-time 60 "https://$APP.azurewebsites.net/" || true)
  echo "$(date -u +%H:%M:%S) $code"; sleep 10
done
rm -f "$TMP"*
