export MSYS_NO_PATHCONV=1
# レプリケーションを無効にしてから（有効化から 1 時間たつまでは拒否される）、リソース グループごと消す
az monitor log-analytics workspace update -g rg-wr-demo -n law-wr --replication-enabled false --query "replication.provisioningState" -o tsv
until [ "$(az monitor log-analytics workspace show -g rg-wr-demo -n law-wr --query replication.provisioningState -o tsv)" != "DisableRequested" ] && [ "$(az monitor log-analytics workspace show -g rg-wr-demo -n law-wr --query replication.provisioningState -o tsv)" != "Disabling" ]; do sleep 30; done
az monitor log-analytics workspace show -g rg-wr-demo -n law-wr --query "replication" -o json
az group delete -n rg-wr-demo --yes
