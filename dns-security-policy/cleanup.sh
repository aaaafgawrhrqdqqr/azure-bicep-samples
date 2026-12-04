export MSYS_NO_PATHCONV=1
# リソース グループごと削除し、残りがないかを確かめる
RG=rg-ds-demo
az group delete -n $RG --yes
az group exists -n $RG
