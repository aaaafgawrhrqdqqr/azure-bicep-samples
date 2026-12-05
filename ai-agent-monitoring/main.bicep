// Application Insights で AI エージェントを監視する（検証用）
// Foundry（AIServices）、プロジェクト、gpt-4.1-nano のデプロイ、
// Log Analytics ワークスペース、ワークスペース ベースの Application Insights、
// 指定したユーザーへの Foundry User ロールを作る。
// Application Insights とプロジェクトの接続は Foundry ポータル（エージェント ⇒ トレース ⇒ 接続）で行う。

@description('リージョン')
param location string = resourceGroup().location

@description('Foundry リソース名（カスタム サブドメインにも使う。グローバルで一意）')
param foundryName string = 'fdy-aim-${uniqueString(resourceGroup().id)}'

@description('プロジェクト名')
param projectName string = 'proj-aim'

@description('デプロイするモデル（料金が一番安いもの）')
param modelName string = 'gpt-4.1-nano'

@description('モデルのバージョン')
param modelVersion string = '2025-04-14'

@description('デプロイの容量（グローバル標準では 1 = 1,000 TPM。料金はトークン数だけで決まる）')
param capacity int = 50

@description('Foundry User を割り当てるユーザーのオブジェクト ID')
param principalId string

// Foundry User（旧 Azure AI User）の組み込みロール定義 ID
var foundryUserRoleId = '53ca6127-db72-4b80-b1b0-d745d6d5456d' // allow-guid

resource foundry 'Microsoft.CognitiveServices/accounts@2025-06-01' = {
  name: foundryName
  location: location
  kind: 'AIServices'
  sku: {
    name: 'S0'
  }
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    customSubDomainName: foundryName
    allowProjectManagement: true
    disableLocalAuth: true
    publicNetworkAccess: 'Enabled'
  }
}

resource project 'Microsoft.CognitiveServices/accounts/projects@2025-06-01' = {
  parent: foundry
  name: projectName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {}
}

// プロジェクトとデプロイを同時に作ると RequestConflict になるので順番に作る
resource deployment 'Microsoft.CognitiveServices/accounts/deployments@2025-06-01' = {
  parent: foundry
  name: modelName
  dependsOn: [
    project
  ]
  sku: {
    name: 'GlobalStandard'
    capacity: capacity
  }
  properties: {
    model: {
      format: 'OpenAI'
      name: modelName
      version: modelVersion
    }
  }
}

resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: 'law-aim'
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

resource appi 'Microsoft.Insights/components@2020-02-02' = {
  name: 'appi-aim'
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: law.id
  }
}

resource foundryUser 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  scope: foundry
  name: guid(foundry.id, principalId, foundryUserRoleId)
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', foundryUserRoleId)
    principalId: principalId
    principalType: 'User'
  }
}

output foundryName string = foundry.name
output projectEndpoint string = 'https://${foundryName}.services.ai.azure.com/api/projects/${projectName}'
output appInsightsName string = appi.name
