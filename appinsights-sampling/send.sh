#!/usr/bin/env bash
# サンプラーを変えて、同じ数の要求を送る
# 使い方: bash send.sh <ロール名> [サンプラー] [引数]
#   bash send.sh sp-none   microsoft.fixed_percentage 1.0   # サンプリングなし（100%）
#   bash send.sh sp-fixed  microsoft.fixed_percentage 0.1   # 固定レート 10%
#   bash send.sh sp-default                                 # 既定（レート制限 5 トレース/秒）
set -euo pipefail
export MSYS_NO_PATHCONV=1
RG=${RG:-rg-sp-demo}
APPI=${APPI:-appi-sp-demo}
PY=${PY:-python}
COUNT=${COUNT:-1000}
RATE=${RATE:-50}

SUB=$(az account show --query id -o tsv)
# 接続文字列は表示せず、環境変数で渡す
export APPLICATIONINSIGHTS_CONNECTION_STRING=$(az rest --method get \
  --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Insights/components/$APPI?api-version=2020-02-02" \
  --query properties.ConnectionString -o tsv)

export OTEL_SERVICE_NAME=$1
unset OTEL_TRACES_SAMPLER OTEL_TRACES_SAMPLER_ARG
[ -n "${2:-}" ] && export OTEL_TRACES_SAMPLER=$2
[ -n "${3:-}" ] && export OTEL_TRACES_SAMPLER_ARG=$3

echo "role=$1 sampler=${2:-(default)} arg=${3:-}"
"$PY" "$(dirname "$0")/send.py" "$COUNT" "$RATE"
