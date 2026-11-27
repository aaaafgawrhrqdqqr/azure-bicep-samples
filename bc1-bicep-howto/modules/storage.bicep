// ストレージ アカウントとコンテナー
import { containerType } from '../shared/types.bicep'

@description('ストレージ アカウント名（3〜24 文字、小文字と数字）')
@minLength(3)
@maxLength(24)
param storageAccountName string

@description('場所')
param location string

@description('SKU')
param skuName string

@description('作るコンテナー')
param containers containerType[]

@description('タグ')
param tags object

resource storageAccount 'Microsoft.Storage/storageAccounts@2025-06-01' = {
  name: storageAccountName
  location: location
  tags: tags
  sku: {
    name: skuName
  }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
    supportsHttpsTrafficOnly: true
  }

  // 子リソースは入れ子で書く（名前の組み立ては Bicep に任せる）
  resource blobService 'blobServices' = {
    name: 'default'
  }
}

// ループで複数のコンテナーを作る。parent で親を指定する
resource blobContainers 'Microsoft.Storage/storageAccounts/blobServices/containers@2025-06-01' = [
  for container in containers: {
    parent: storageAccount::blobService
    name: container.name
    properties: {
      publicAccess: container.?publicAccess ?? 'None'
    }
  }
]

@description('ストレージ アカウントのリソース ID')
output storageAccountId string = storageAccount.id

@description('Blob のエンドポイント')
output blobEndpoint string = storageAccount.properties.primaryEndpoints.blob
