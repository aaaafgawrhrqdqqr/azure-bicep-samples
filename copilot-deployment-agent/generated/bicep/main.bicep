targetScope = 'subscription'

param rgName string = 'rg-dp-demo'
param location string = 'japaneast'

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: rgName
  location: location
}

module aspRgDpDemoF1 './modules/asp-rg-dp-demo-f1.bicep' = {
  name: 'asp-rg-dp-demo-f1'
  scope: rg
  params: {
    location: location
  }
}

module stdpdemojpeastsa './modules/stdpdemojpeastsa.bicep' = {
  name: 'stdpdemojpeastsa'
  scope: rg
  params: {
    location: location
    // storageBlobDataContributorPrincipalIds is intentionally omitted to avoid a circular dependency:
    // the web app depends on the storage account outputs, and the storage account would depend on the web app if we wired the principalId here.
  }
}

module blobDefaultContainer './modules/blob-default-container.bicep' = {
  name: 'blob-default-container'
  scope: rg
  params: {
    stdpdemojpeastsa_id: stdpdemojpeastsa.outputs.id
  }
}

module webRgDpDemoPy './modules/web-rg-dp-demo-py.bicep' = {
  name: 'web-rg-dp-demo-py'
  scope: rg
  params: {
    location: location
    aspRgDpDemoF1Id: aspRgDpDemoF1.outputs.id
    stdpdemojpeastsaId: stdpdemojpeastsa.outputs.id
    stdpdemojpeastsaBlob: stdpdemojpeastsa.outputs.primaryEndpointsBlob
  }
}