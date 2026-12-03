az group create -n rg-lc-demo -l japaneast -o none
az monitor log-analytics workspace create -g rg-lc-demo -n law-lc -l japaneast --query provisioningState -o tsv
LAW=$(az monitor log-analytics workspace show -g rg-lc-demo -n law-lc --query id -o tsv)
COLS='[{"name":"TimeGenerated","type":"datetime"},{"name":"Level","type":"string"},{"name":"Message","type":"string"},{"name":"Payload","type":"string"}]'
for t in AppRaw_CL:Analytics AppSlim_CL:Analytics AppBasic_CL:Basic; do
  n=${t%%:*}; p=${t##*:}
  az rest --method put --url "https://management.azure.com$LAW/tables/$n?api-version=2022-10-01" --body "{\"properties\":{\"plan\":\"$p\",\"schema\":{\"name\":\"$n\",\"columns\":$COLS}}}" --query "{n:name,plan:properties.plan,s:properties.provisioningState}" -o tsv
done
