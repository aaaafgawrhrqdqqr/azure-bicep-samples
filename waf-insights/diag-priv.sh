az network application-gateway show -g rg-wafi-demo -n agw-priv --query "frontendIPConfigurations[].{name:name,private:privateIPAddress,public:publicIPAddress.id}" -o tsv
AGW=$(az network application-gateway show -g rg-wafi-demo -n agw-priv --query id -o tsv)
LAW=$(az monitor log-analytics workspace show -g rg-wafi-demo -n law-wafi --query id -o tsv)
az monitor diagnostic-settings create -n diag-agw-priv --resource $AGW --workspace $LAW --export-to-resource-specific true --logs '[{"category":"ApplicationGatewayAccessLog","enabled":true},{"category":"ApplicationGatewayFirewallLog","enabled":true}]' --query logAnalyticsDestinationType -o tsv
