# 2 分おきに 100 件を送り、ストレージのコンテナーと BLOB の数を記録する（60 分）
SA=$(az storage account list -g rg-le-demo --query "[0].name" -o tsv)
for b in $(seq 2 31); do
  bash send.sh $b >> send.log
  c=$(az storage container list --account-name $SA --auth-mode key --query "[].name" -o tsv 2>/dev/null | tr '\n' ' ')
  n=$( [ -n "$c" ] && for x in $c; do az storage blob list --account-name $SA --auth-mode key -c $x --query "length(@)" -o tsv 2>/dev/null; done | paste -sd+ )
  echo "$(date -u +%H:%M:%S) containers=[$c] blobs=$n" >> watch.log
  sleep 100
done
