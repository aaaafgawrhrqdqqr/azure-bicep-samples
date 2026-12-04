# Data Factory のリンクされたサービス・データセット・パイプラインの JSON を作る（03-pipeline.sh から呼ぶ）
import json, sys
kind, kv, stg, app_id, tenant, cert, days = sys.argv[1:8]
kvref = {"type": "AzureKeyVaultSecret", "store": {"referenceName": "LS_KeyVault", "type": "LinkedServiceReference"}, "secretName": cert}
# Microsoft 365 のコネクタは Key Vault の「証明書」を読めなかった（embeddedCertData が null）。PFX の base64 を普通のシークレットにして参照する
kvref_b64 = dict(kvref, secretName=cert + "-b64")
# 件名・本文・アドレスは取らない（メタデータの列だけ）
cols = ["id", "createdDateTime", "receivedDateTime", "sentDateTime", "hasAttachments",
        "importance", "isRead", "isDraft", "inferenceClassification", "conversationId", "internetMessageId"]
body = {
  "ls-kv": {"properties": {"type": "AzureKeyVault", "typeProperties": {"baseUrl": f"https://{kv}.vault.azure.net/"}}},
  "ls-m365": {"properties": {"type": "Office365", "typeProperties": {
      "office365TenantId": tenant, "servicePrincipalTenantId": tenant, "servicePrincipalId": app_id,
      "servicePrincipalCredentialType": "ServicePrincipalCert", "servicePrincipalEmbeddedCert": kvref_b64}}},
  "ls-blob": {"properties": {"type": "AzureBlobStorage", "typeProperties": {
      "serviceEndpoint": f"https://{stg}.blob.core.windows.net/", "accountKind": "StorageV2", "tenant": tenant,
      "servicePrincipalId": app_id, "servicePrincipalCredentialType": "ServicePrincipalCert", "servicePrincipalCredential": kvref}}},
  "ds-m365": {"properties": {"type": "Office365Table",
      "linkedServiceName": {"referenceName": "LS_M365", "type": "LinkedServiceReference"},
      "typeProperties": {"tableName": "BasicDataSet_v0.Message_v1"}}},
  "ds-blob": {"properties": {"type": "Binary",
      "linkedServiceName": {"referenceName": "LS_Blob", "type": "LinkedServiceReference"},
      "typeProperties": {"location": {"type": "AzureBlobStorageLocation", "container": "mgdc", "folderPath": "message"}}}},
  "pl": {"properties": {"activities": [{"name": "CopyMessages", "type": "Copy",
      "inputs": [{"referenceName": "DS_M365_Message", "type": "DatasetReference"}],
      "outputs": [{"referenceName": "DS_Blob_Message", "type": "DatasetReference"}],
      "typeProperties": {
        "source": {"type": "Office365Source", "dateFilterColumn": "createdDateTime",
                   "startTime": {"value": f"@adddays(utcnow(), -{days})", "type": "Expression"},
                   "endTime": {"value": "@utcnow()", "type": "Expression"},
                   "outputColumns": [{"name": c} for c in cols]},
        "sink": {"type": "BinarySink", "storeSettings": {"type": "AzureBlobStorageWriteSettings"}},
        "dataIntegrationUnits": 2}}]}},
}[kind]
print(json.dumps(body))
