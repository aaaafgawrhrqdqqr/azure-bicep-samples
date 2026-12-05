@minLength(3)
@maxLength(63)
param containerName string = 'blob-default-container'

param stdpdemojpeastsa_id string

var stdpdemojpeastsa_name = last(split(stdpdemojpeastsa_id, '/'))

resource storageAccount 'Microsoft.Storage/storageAccounts@2026-04-01' existing = {
  name: stdpdemojpeastsa_name
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2026-04-01' existing = {
  parent: storageAccount
  name: 'default'
}

resource container 'Microsoft.Storage/storageAccounts/blobServices/containers@2026-04-01' = {
  parent: blobService
  name: containerName
  properties: {
    publicAccess: 'None'
    metadata: {}
  }
}

output id string = container.id
output name string = container.name
output publicAccess string = container.properties.publicAccess