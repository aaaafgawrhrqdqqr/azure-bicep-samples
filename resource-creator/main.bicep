// リソースの作成日と作成者を調べる検証用（無料または数円のリソースだけ）
param location string = resourceGroup().location
param suffix string = uniqueString(resourceGroup().id)

resource st 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: 'strcrt${suffix}'
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: { allowBlobPublicAccess: false, minimumTlsVersion: 'TLS1_2' }
}

resource id 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: 'id-rcrt'
  location: location
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2024-05-01' = {
  name: 'nsg-rcrt'
  location: location
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-rcrt'
  location: location
  properties: {
    addressSpace: { addressPrefixes: [ '10.80.0.0/16' ] }
    subnets: [ { name: 'default', properties: { addressPrefix: '10.80.0.0/24', networkSecurityGroup: { id: nsg.id } } } ]
  }
}
