export MSYS_NO_PATHCONV=1
# プライマリ（東日本）に戻す（スイッチバック）
date -u +%H:%M:%S
az monitor log-analytics workspace failback -g rg-wr-demo --workspace-name law-wr --no-wait
date -u +%H:%M:%S
