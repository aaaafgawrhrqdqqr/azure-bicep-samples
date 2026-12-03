export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で / などがパスに変換されないようにする
# 配信元の App Service（F1）と、Front Door Standard（プロファイル、エンドポイント、配信元グループ、配信元、ルート）を作る
SFX=$(date +%m%d%H%M)
az group create -n rg-fd-demo -l japanwest -o none
az appservice plan create -g rg-fd-demo -n plan-fd --sku F1 --is-linux -l japanwest -o none
APP=app-fd-$SFX
az webapp create -g rg-fd-demo -p plan-fd -n $APP --runtime "NODE:22-lts" -o none
APPHOST=$(az webapp show -g rg-fd-demo -n $APP --query defaultHostName -o tsv)
az afd profile create -g rg-fd-demo --profile-name afd-fd --sku Standard_AzureFrontDoor -o none
az afd endpoint create -g rg-fd-demo --profile-name afd-fd --endpoint-name ep-fd-$SFX --enabled-state Enabled --query hostName -o tsv
az afd origin-group create -g rg-fd-demo --profile-name afd-fd --origin-group-name og-fd --probe-request-type GET --probe-protocol Https --probe-interval-in-seconds 120 --probe-path / --sample-size 4 --successful-samples-required 3 --additional-latency-in-milliseconds 50 -o none
az afd origin create -g rg-fd-demo --profile-name afd-fd --origin-group-name og-fd --origin-name app --host-name $APPHOST --origin-host-header $APPHOST --priority 1 --weight 1000 --enabled-state Enabled --http-port 80 --https-port 443 -o none
az afd route create -g rg-fd-demo --profile-name afd-fd --endpoint-name ep-fd-$SFX --route-name rt-fd --origin-group og-fd --supported-protocols Https --https-redirect Disabled --forwarding-protocol HttpsOnly --link-to-default-domain Enabled -o none
echo "app: $APPHOST"
