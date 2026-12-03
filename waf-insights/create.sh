az group create -n rg-wafi-demo -l japaneast -o none
az network vnet create -g rg-wafi-demo -n vnet-wafi --address-prefixes 10.40.0.0/16 --subnet-name snet-agw --subnet-prefixes 10.40.0.0/24 -o none
az network vnet subnet create -g rg-wafi-demo --vnet-name vnet-wafi -n snet-vm --address-prefixes 10.40.1.0/24 -o none
az vm create -g rg-wafi-demo -n vm-web --image Ubuntu2404 --size Standard_B1s --vnet-name vnet-wafi --subnet snet-vm --public-ip-address "" --nsg "" --admin-username azureuser --generate-ssh-keys --custom-data cloud-init.yaml --query privateIpAddress -o tsv
az monitor log-analytics workspace create -g rg-wafi-demo -n law-wafi -l japaneast --query provisioningState -o tsv
az network application-gateway waf-policy create -g rg-wafi-demo -n wafpol-wafi --query "{mode:policySettings.mode,state:policySettings.state,rules:managedRules.managedRuleSets[0].ruleSetType,ver:managedRules.managedRuleSets[0].ruleSetVersion}" -o tsv
