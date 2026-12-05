#!/bin/bash
# リソース グループを消す（Key Vault は論理削除の状態で残る。すぐ消すなら purge）
source <(sed 's/ /\n/' env.txt)
az group delete -n rg-nsp-demo --yes
az group exists -n rg-nsp-demo
# az keyvault purge -n $KV   # 必要なら（元に戻せない）
