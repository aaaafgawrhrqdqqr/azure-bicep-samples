# stmx1 には多め、stmx2 には少なめに Blob の操作を送る（存在しない Blob の取得で 404 も出す）
echo hello > /tmp/mx.txt
for n in 1 2; do
  A=$(az storage account list -g rg-mx-demo --query "[?starts_with(name,'stmx$n')].name | [0]" -o tsv)
  K=$(az storage account keys list -g rg-mx-demo -n $A --query [0].value -o tsv)
  az storage container create -n data --account-name $A --account-key "$K" -o none
done
for i in $(seq 1 ${1:-15}); do
  for n in 1 2; do
    A=$(az storage account list -g rg-mx-demo --query "[?starts_with(name,'stmx$n')].name | [0]" -o tsv)
    K=$(az storage account keys list -g rg-mx-demo -n $A --query [0].value -o tsv)
    c=$(( n == 1 ? 4 : 1 ))
    for j in $(seq 1 $c); do
      az storage blob upload -c data -n b$i-$j.txt -f /tmp/mx.txt --account-name $A --account-key "$K" --overwrite -o none 2>/dev/null
      az storage blob list -c data --account-name $A --account-key "$K" --num-results 5 -o none 2>/dev/null
      az storage blob download -c data -n nothing.txt -f /tmp/nothing.txt --account-name $A --account-key "$K" -o none 2>/dev/null || true
    done
    unset K
  done
  echo "$(date +%T) loop $i"
  sleep 30
done
