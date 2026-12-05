param location string = resourceGroup().location
param namePrefix string = 'web-dp-demo-'
param planId string
param blobEndpoint string

resource webApp 'Microsoft.Web/sites@2025-03-01' = {
  name: '${namePrefix}${uniqueString(resourceGroup().id)}'
  location: location
  kind: 'app,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: planId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'PYTHON|3.14'
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      appSettings: [
        {
          name: 'STORAGE_BLOB_ENDPOINT'
          value: blobEndpoint
        }
      ]
    }
  }
}

output principalId string = webApp.identity.principalId
