#!/usr/bin/env bash
# Application InsightsにKQLで問い合わせる（拡張機能を入れずにRESTで）。使い方: bash aiq.sh <AppId> "<KQL>"
export MSYS_NO_PATHCONV=1
python -c "import json,sys;print(json.dumps({'query':sys.argv[1],'timespan':'PT2H'}))" "$2" > aiq-body.json
az rest --method post --resource https://api.applicationinsights.io --url "https://api.applicationinsights.io/v1/apps/$1/query" --body @aiq-body.json --query "tables[0].rows" -o tsv
