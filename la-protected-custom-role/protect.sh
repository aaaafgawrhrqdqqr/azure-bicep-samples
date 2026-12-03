export MSYS_NO_PATHCONV=1  # Git Bash（Windows）で /subscriptions/... がパスに変換されないようにする
# Secret_CL の保護レベルを Protected にする（api-version 2025-02-01 では反映されなかったので 2026-03-01 を使う）
LAW=$(az monitor log-analytics workspace show -g rg-cr-demo -n law-cr --query id -o tsv)
az rest --method patch --url "https://management.azure.com$LAW/tables/Secret_CL?api-version=2026-03-01" --body '{"properties": {"protectionLevel": "Protected"}}' --query "properties.protectionLevel" -o tsv
