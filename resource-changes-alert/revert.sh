#!/usr/bin/env bash
# 元に戻す（どちらもアラートの条件には当たらない変更）
set -e; . ./env.sh
az storage account update -g "$RG" -n "$STG" --allow-blob-public-access false --query allowBlobPublicAccess -o tsv
az network nsg rule delete -g "$RG" --nsg-name nsg-rc-demo -n "${1:-allow-ssh-any}"
