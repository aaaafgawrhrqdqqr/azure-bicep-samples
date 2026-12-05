@description('Prefix for the storage account name. Must match ^[a-z0-9]+$ and be 11 chars or fewer to allow uniqueString suffixing.')
param namePrefix string = 'stdpdemojpe'

@description('Location for all resources in this module.')
param location string = resourceGroup().location

@description('Tags to apply to the storage account.')
param tags object = {}

@description('Principal IDs to assign the Storage Blob Data Contributor role to.')
param storageBlobDataContributorPrincipalIds array = []

@description('PrincipalId from web-rg-dp-demo-py (optional). This will be combined with storageBlobDataContributorPrincipalIds when present.')
param webRgDpDemoPyPrincipalId string = ''

var storageAccountName = '${namePrefix}${uniqueString(resourceGroup().id)}'
var storageBlobDataContributorRoleDefinitionId = '<Storage Blob Data Contributor のロール定義 ID>'

// combine provided principal ids and the single web app principal if supplied
var effectivePrincipalIds = concat(storageBlobDataContributorPrincipalIds, webRgDpDemoPyPrincipalId != '' ? [webRgDpDemoPyPrincipalId] : [])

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

// Role assignments scoped to the storage account for each principal
resource roleAssignments 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for principalId in effectivePrincipalIds: if (principalId != '') {
  name: guid(storageAccount.id, principalId, storageBlobDataContributorRoleDefinitionId)
  scope: storageAccount
  properties: {
    principalId: principalId
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', storageBlobDataContributorRoleDefinitionId)
    principalType: 'ServicePrincipal'
  }
}]

output id string = storageAccount.id
output name string = storageAccount.name
output primaryEndpointsBlob string = storageAccount.properties.primaryEndpoints.blob