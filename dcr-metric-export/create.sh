SFX=$(date +%m%d%H%M)
az group create -n rg-mx-demo -l japaneast -o none
for n in 1 2; do
  az storage account create -g rg-mx-demo -n stmx$n$SFX -l japaneast --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 --allow-blob-public-access false --query provisioningState -o tsv
done
az monitor log-analytics workspace create -g rg-mx-demo -n law-mx -l japaneast --query provisioningState -o tsv
ST1=$(az storage account show -g rg-mx-demo -n stmx1$SFX --query id -o tsv)
LAW=$(az monitor log-analytics workspace show -g rg-mx-demo -n law-mx --query id -o tsv)
az monitor diagnostic-settings create -n diag-blob --resource "$ST1/blobServices/default" --workspace $LAW --metrics '[{"category":"Transaction","enabled":true}]' --query "metrics[0].category" -o tsv
echo $SFX
