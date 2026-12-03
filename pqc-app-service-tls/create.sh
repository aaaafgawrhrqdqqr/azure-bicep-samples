# 無料（F1）の App Service プランと Web アプリを作り、既定のホスト名を表示する
SFX=$(date +%m%d%H%M)
az group create -n rg-pq-demo -l japanwest -o none
az appservice plan create -g rg-pq-demo -n plan-pq --sku F1 --is-linux -l japanwest -o none
az webapp create -g rg-pq-demo -p plan-pq -n app-pq-$SFX --runtime "NODE:22-lts" --query defaultHostName -o tsv
