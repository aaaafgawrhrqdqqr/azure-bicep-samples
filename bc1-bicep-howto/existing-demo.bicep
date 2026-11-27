// 既存のストレージ アカウントを参照して、プロパティを読む（作成も変更もしない）
@description('既存のストレージ アカウント名')
param storageAccountName string

resource storageAccount 'Microsoft.Storage/storageAccounts@2025-06-01' existing = {
  name: storageAccountName
}

output skuName string = storageAccount.sku.name
output minimumTlsVersion string = storageAccount.properties.minimumTlsVersion
output tags object = storageAccount.tags
