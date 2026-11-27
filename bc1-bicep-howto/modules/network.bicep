// 仮想ネットワークとサブネット
@description('仮想ネットワーク名')
param vnetName string

@description('場所')
param location string

@description('アドレス空間')
param addressPrefix string

@description('サブネット名とアドレス')
param subnets {
  name: string
  prefix: string
}[]

@description('タグ')
param tags object

resource virtualNetwork 'Microsoft.Network/virtualNetworks@2026-03-01' = {
  name: vnetName
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        addressPrefix
      ]
    }
    // プロパティの中でもループを使える
    subnets: [
      for subnet in subnets: {
        name: subnet.name
        properties: {
          addressPrefix: subnet.prefix
        }
      }
    ]
  }
}

@description('仮想ネットワークのリソース ID')
output vnetId string = virtualNetwork.id
