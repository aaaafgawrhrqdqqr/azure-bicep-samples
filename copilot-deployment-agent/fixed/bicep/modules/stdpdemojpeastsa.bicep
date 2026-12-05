@description('Prefix for the storage account name. Must match ^[a-z0-9]+$ and be 11 chars or fewer to allow uniqueString suffixing.')
param namePrefix string = 'stdpdemojpe'

param location string = resourceGroup().location
param tags object = {}

var storageAccountName = '${namePrefix}${uniqueString(resourceGroup().id)}'

resource storageAccount 'Microsoft.Storage/storageAccounts@2026-04-01' = {
  name: storageAccountName
  location: location
  tags: tags
  kind: 'StorageV2'
  sku: {
    name: 'Standard_LRS'
  }
  properties: {
    accessTier: 'Hot'
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
  }
}

output id string = storageAccount.id
output name string = storageAccount.name
output primaryEndpointsBlob string = storageAccount.properties.primaryEndpoints.blob
