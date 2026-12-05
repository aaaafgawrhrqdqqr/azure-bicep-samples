#!/usr/bin/env bash
# ③ Azure Monitor のデータ ソース（Grafana が最初から持っている。認証はマネージド ID）を確かめ、
#    メトリック 2 つとログ 2 つのパネルを持つダッシュボードを読み込む
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
az grafana data-source list -n "$GF" -g "$RG" --query "[].{name:name, type:type, auth:jsonData.azureAuthType}" -o table
DS=$(az grafana data-source show -n "$GF" -g "$RG" --data-source "Azure Monitor" --query uid -o tsv)
SUB=$(az account show --query id -o tsv)
# 既定のサブスクリプションを入れる。空のままだと「Save & test」の Log Analytics の確認が InsufficientAccessError になった
#（監視閲覧者をリソース グループだけに付けたとき）
az grafana data-source show -n "$GF" -g "$RG" --data-source "Azure Monitor" -o json   | python -c "import json,sys; d=json.load(sys.stdin); d['jsonData']['subscriptionId']=sys.argv[1]; print(json.dumps(d))" "$SUB" > ds.out.json
az grafana data-source update -n "$GF" -g "$RG" --data-source "Azure Monitor" --definition @ds.out.json --query "message" -o tsv
LAW_ID=$(az monitor log-analytics workspace show -n "$LAW" -g "$RG" --query id -o tsv)
sed -e "s|__DS__|$DS|g" -e "s|__SUB__|$SUB|g" -e "s|__RG__|$RG|g" -e "s|__ST__|$ST|g" -e "s|__LOC__|$LOC|g" -e "s|__LAW_ID__|$LAW_ID|g" \
  dashboard.template.json > dashboard.out.json
az grafana dashboard create -n "$GF" -g "$RG" --definition @dashboard.out.json --overwrite true --query "{status:status, url:url}" -o tsv
