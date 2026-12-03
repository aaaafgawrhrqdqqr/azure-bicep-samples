# リソース グループとワークスペースを作る
az group create -n rg-qa-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-qa-demo -n law-qa -l japaneast --query provisioningState -o tsv
