$ErrorActionPreference = 'Stop'
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$rg = 'rg-rename-demo'; $loc = 'japaneast'
$exp = (Get-Date).AddDays(1).ToString('yyyy-MM-dd')
az group create -n $rg -l $loc --tags expires=$exp purpose=rename-test --query properties.provisioningState -o tsv
az network nsg create -g $rg -n nsg-web --query NewNSG.provisioningState -o tsv
az network vnet create -g $rg -n vnet-web --address-prefixes 10.20.0.0/16 --subnet-name snet-web --subnet-prefixes 10.20.1.0/24 --network-security-group nsg-web --query newVNet.provisioningState -o tsv
az network nic create -g $rg -n nic-web01 --vnet-name vnet-web --subnet snet-web --query NewNIC.provisioningState -o tsv
az vm create -g $rg -n vm-web01 --image Ubuntu2204 --size Standard_B1s --nics nic-web01 `
  --admin-username azureuser --generate-ssh-keys --os-disk-name osdisk-web01 --storage-sku Standard_LRS `
  --os-disk-delete-option Detach --nic-delete-option Detach --query powerState -o tsv
