targetScope = 'subscription'

param rgName string = 'rg-dp-demo'
param location string = 'japaneast'
@allowed(['F1', 'B1'])
param skuName string = 'F1'
@description('Storage Blob Data Contributor のロール定義 ID')
param blobDataContributorRoleId string

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: rgName
  location: location
}

module st './modules/stdpdemojpeastsa.bicep' = {
  name: 'st'
  scope: rg
  params: {
    location: location
  }
}

module container './modules/blob-default-container.bicep' = {
  name: 'container'
  scope: rg
  params: {
    stdpdemojpeastsa_id: st.outputs.id
  }
}

module plan './modules/plan.bicep' = {
  name: 'plan'
  scope: rg
  params: {
    location: location
    skuName: skuName
  }
}

module web './modules/web.bicep' = {
  name: 'web'
  scope: rg
  params: {
    location: location
    planId: plan.outputs.id
    blobEndpoint: st.outputs.primaryEndpointsBlob
  }
}

module role './modules/role.bicep' = {
  name: 'role'
  scope: rg
  params: {
    storageAccountName: st.outputs.name
    principalId: web.outputs.principalId
    roleDefinitionId: blobDataContributorRoleId
  }
}
