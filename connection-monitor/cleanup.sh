#!/usr/bin/env bash
# ⑦ 片付け。接続モニターは NetworkWatcherRG にできるので、RG とは別に消す
. ./env.sh
az rest --method delete --url "https://management.azure.com$CMID?api-version=$API"
az group delete -n "$RG" --yes
az network watcher connection-monitor list -l "$LOC" --query "[].name" -o tsv
