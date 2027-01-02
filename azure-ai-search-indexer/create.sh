. ./env.sh
az group create -n $RG -l $LOC --tags expires=2027-01-03 purpose=blog-demo -o none
az storage account create -g $RG -n $ST -l $LOC --sku Standard_LRS --kind StorageV2 --allow-blob-public-access false -o none
az search service create -g $RG -n $SS -l $LOC --sku free -o none
CS=$(az storage account show-connection-string -g $RG -n $ST --query connectionString -o tsv | tr -d '\r')
az storage container create --connection-string "$CS" -n docs -o none
for i in 1 2 3; do echo "{\"title\":\"doc$i\",\"body\":\"version 1 of doc$i\"}" > "$SCR/doc$i.json"; az storage blob upload --connection-string "$CS" -c docs -f "$SCR/doc$i.json" -n doc$i.json -o none --only-show-errors; done
printf '{"name":"ds-blob","type":"azureblob","credentials":{"connectionString":"%s"},"container":{"name":"docs"}}' "$CS" > "$SCR/ds.json"
rest PUT /datasources/ds-blob "$SCR/ds.json" | tail -1; rm -f "$SCR/ds.json"
cat > "$SCR/ix.json" <<'J'
{"name":"ix-docs","fields":[{"name":"id","type":"Edm.String","key":true},{"name":"title","type":"Edm.String","searchable":true},{"name":"body","type":"Edm.String","searchable":true},{"name":"metadata_storage_name","type":"Edm.String","filterable":true}]}
J
rest PUT /indexes/ix-docs "$SCR/ix.json" | tail -1
