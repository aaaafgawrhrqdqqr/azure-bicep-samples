#!/bin/bash
# 関連付けのアクセス モードを切り替える（引数：Learning か Enforced）
export MSYS_NO_PATHCONV=1
for A in assoc-st assoc-kv; do
  az network perimeter association update -n $A -g rg-nsp-demo --perimeter-name nsp-demo --access-mode $1 --query accessMode -o tsv
done
