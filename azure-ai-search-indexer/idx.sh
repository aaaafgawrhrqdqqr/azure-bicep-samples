. ./env.sh
cat > "$SCR/ixr.json" <<J
{"name":"ix-idxr","dataSourceName":"ds-blob","targetIndexName":"ix-docs","parameters":{"maxFailedItems":${1:-0},"maxFailedItemsPerBatch":${1:-0},"configuration":{"parsingMode":"json"}},
 "fieldMappings":[{"sourceFieldName":"metadata_storage_path","targetFieldName":"id","mappingFunction":{"name":"base64Encode"}}]}
J
rest PUT /indexers/ix-idxr "$SCR/ixr.json" | tail -1
