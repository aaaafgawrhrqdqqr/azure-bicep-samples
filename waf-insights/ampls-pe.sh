LAW=$(az monitor log-analytics workspace show -g rg-wafi-demo -n law-wafi --query id -o tsv)
AMPLS=$(az monitor private-link-scope show -g rg-wafi-demo -n ampls-wafi --query id -o tsv)
az monitor private-link-scope scoped-resource create -g rg-wafi-demo --scope-name ampls-wafi -n law-wafi --linked-resource $LAW -o none
az network private-endpoint create -g rg-wafi-demo -n pe-ampls --vnet-name vnet-wafi --subnet snet-pe --private-connection-resource-id $AMPLS --group-id azuremonitor --connection-name pe-ampls-conn -o none
ZONES="privatelink.monitor.azure.com privatelink.oms.opinsights.azure.com privatelink.ods.opinsights.azure.com privatelink.agentsvc.azure-automation.net privatelink.blob.core.windows.net"
for z in $ZONES; do
  az network private-dns zone create -g rg-wafi-demo -n $z -o none
  az network private-dns link vnet create -g rg-wafi-demo -z $z -n link-wafi -v vnet-wafi -e false -o none
done
az network private-endpoint dns-zone-group create -g rg-wafi-demo --endpoint-name pe-ampls -n default --private-dns-zone privatelink.monitor.azure.com --zone-name z1 -o none
i=2; for z in $(echo $ZONES | cut -d' ' -f2-); do
  az network private-endpoint dns-zone-group add -g rg-wafi-demo --endpoint-name pe-ampls -n default --private-dns-zone $z --zone-name z$i -o none; i=$((i+1))
done
az network private-dns record-set a list -g rg-wafi-demo -z privatelink.monitor.azure.com --query "[].{n:name,ip:aRecords[0].ipv4Address}" -o tsv
