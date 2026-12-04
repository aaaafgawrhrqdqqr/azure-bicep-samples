export MSYS_NO_PATHCONV=1
# セカンダリ（西日本）に切り替える。有効化から 24 時間たつまでは拒否される
date -u +%H:%M:%S
az monitor log-analytics workspace failover -g rg-wr-demo --workspace-name law-wr --location japanwest --no-wait
date -u +%H:%M:%S
