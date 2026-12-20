@description('Service Busの名前空間の名前（全世界で一意）')
param namespaceName string = 'sb-sas-${uniqueString(resourceGroup().id)}'
param location string = resourceGroup().location
@description('trueにすると、SAS（ローカル認証）で接続できなくなる')
param disableLocalAuth bool = false

resource ns 'Microsoft.ServiceBus/namespaces@2024-01-01' = {
  name: namespaceName
  location: location
  sku: { name: 'Basic', tier: 'Basic' }
  properties: {
    disableLocalAuth: disableLocalAuth
    minimumTlsVersion: '1.2'
  }
}

resource queue 'Microsoft.ServiceBus/namespaces/queues@2024-01-01' = {
  parent: ns
  name: 'orders'
}

// キューのポリシー：送る側と受ける側で権限を分ける
resource sendOnly 'Microsoft.ServiceBus/namespaces/queues/authorizationRules@2024-01-01' = {
  parent: queue
  name: 'send-only'
  properties: { rights: [ 'Send' ] }
}

resource listenOnly 'Microsoft.ServiceBus/namespaces/queues/authorizationRules@2024-01-01' = {
  parent: queue
  name: 'listen-only'
  properties: { rights: [ 'Listen' ] }
  dependsOn: [ sendOnly ]
}

output namespaceName string = ns.name
