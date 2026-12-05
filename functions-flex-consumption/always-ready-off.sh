#!/bin/bash
# 測り終えたら常時準備完了を外す（待機中もベースラインが課金されるため）
az functionapp scale config always-ready delete -g rg-fx-demo -n fx-ready-${S:?} --setting-names http -o none
az functionapp scale config show -g rg-fx-demo -n fx-ready-$S --query alwaysReady
