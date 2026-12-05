#!/bin/bash
# 検証のリソース グループを消す
RG=${RG:-rg-op-demo}
az group delete -n "$RG" --yes --no-wait