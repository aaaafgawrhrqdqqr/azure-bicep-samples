PW="$(openssl rand -base64 24)Aa1!"
az vm create -g rg-wafi-demo -n vm-jump --image MicrosoftWindowsServer:WindowsServer:2025-datacenter-azure-edition-smalldisk:latest --size Standard_B2ms --vnet-name vnet-wafi --subnet snet-jump --public-ip-address "" --nsg "" --admin-username azureuser --admin-password "$PW" --query privateIpAddress -o tsv
unset PW
