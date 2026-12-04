// 正常性モデル：ルート → WebApp（App Service の Http4xx を 1 分ごとに評価）
@description('監視する App Service の名前（同じリソース グループ）')
param appName string

@description('正常性モデルのリージョン（対応リージョンのどれか）')
param location string = resourceGroup().location

param healthModelName string = 'hm-demo'

var readerRoleId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'acdd72a7-3385-48ef-bd42-f606fba81ae7') // 組み込みロール「閲覧者」の定義 ID（全テナント共通） allow-guid

resource app 'Microsoft.Web/sites@2023-12-01' existing = {
  name: appName
}

resource healthModel 'Microsoft.CloudHealth/healthmodels@2026-11-01' = {
  name: healthModelName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {}
}

// モデルの ID に、アプリの「閲覧者」を付ける（自動では付かない）
resource reader 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(app.id, healthModel.id, readerRoleId)
  scope: app
  properties: {
    principalId: healthModel.identity.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: readerRoleId
  }
}

resource auth 'Microsoft.CloudHealth/healthmodels/authenticationsettings@2026-11-01' = {
  parent: healthModel
  name: 'auth-system'
  dependsOn: [reader]
  properties: {
    authenticationKind: 'ManagedIdentity'
    displayName: 'System-assigned identity'
    managedIdentityName: 'SystemAssigned'
  }
}

resource webEntity 'Microsoft.CloudHealth/healthmodels/entities@2026-11-01' = {
  parent: healthModel
  name: 'WebApp'
  properties: {
    displayName: 'Web app'
    impact: 'Standard'
    canvasPosition: { x: 0, y: 200 }
    signalGroups: {
      azureResource: {
        authenticationSetting: auth.name
        azureResourceId: app.id
        signals: [
          {
            name: 'http-4xx'
            displayName: 'HTTP 4xx per minute'
            signalKind: 'AzureResourceMetric'
            metricNamespace: 'Microsoft.Web/sites'
            metricName: 'Http4xx'
            aggregationType: 'Total'
            timeGrain: 'PT1M'
            refreshInterval: 'PT1M'
            dataUnit: 'Count'
            evaluationRules: {
              degradedRule: { operator: 'GreaterThan', threshold: 0 }
              unhealthyRule: { operator: 'GreaterThan', threshold: 5 }
            }
          }
        ]
      }
    }
  }
}

resource rootToWeb 'Microsoft.CloudHealth/healthmodels/relationships@2026-11-01' = {
  parent: healthModel
  name: 'root-to-webapp'
  properties: {
    parentEntityName: healthModel.name
    childEntityName: webEntity.name
  }
}

output healthModelName string = healthModel.name
