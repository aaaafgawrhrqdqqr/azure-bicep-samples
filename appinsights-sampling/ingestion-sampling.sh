#!/usr/bin/env bash
# 取り込み時サンプリング（ポータルの「使用量と推定コスト」⇒「データ サンプリング」）の割合を変える
# 使い方: bash ingestion-sampling.sh 10    … 10% だけ残す
#         bash ingestion-sampling.sh 100   … 元に戻す
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-sp-demo}
APPI=${APPI:-appi-sp-demo}
SUB=$(az account show --query id -o tsv)
URL="https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/components/$APPI?api-version=2020-02-02"

# 今の設定を読み、SamplingPercentage だけを変えて PUT する
BODY=$(az rest --method get --url "$URL" -o json | python -c '
import json, sys
c = json.load(sys.stdin)
p = c["properties"]
print(json.dumps({"location": c["location"], "kind": c["kind"], "tags": c.get("tags") or {},
  "properties": {"Application_Type": p["Application_Type"],
                 "WorkspaceResourceId": p["WorkspaceResourceId"],
                 "IngestionMode": p.get("IngestionMode", "LogAnalytics"),
                 "SamplingPercentage": float(sys.argv[1])}}))' "$1")
az rest --method put --url "$URL" --body "$BODY" --query "properties.SamplingPercentage" -o tsv
