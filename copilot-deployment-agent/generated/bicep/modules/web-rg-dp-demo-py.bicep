param location string = resourceGroup().location

param namePrefix string = 'webrgdpdemopy'

param aspRgDpDemoF1Id string
param stdpdemojpeastsaId string
param stdpdemojpeastsaBlob string

var siteName = '${namePrefix}${uniqueString(resourceGroup().id)}'

resource webApp 'Microsoft.Web/sites@2025-03-01' = {
  name: siteName
  location: location
  kind: 'app'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: aspRgDpDemoF1Id
    httpsOnly: true
    clientAffinityEnabled: false
    siteConfig: {
      linuxFxVersion: 'PYTHON|3.11'
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      alwaysOn: false
      appSettings: [
        {
          name: 'STORAGE_ACCOUNT_ID'
          value: stdpdemojpeastsaId
        }
        {
          name: 'STORAGE_BLOB_ENDPOINT'
          value: stdpdemojpeastsaBlob
        }
      ]
    }
  }
  tags: {}
}

output id string = webApp.id
output name string = webApp.name
output principalId string = webApp.identity.principalId