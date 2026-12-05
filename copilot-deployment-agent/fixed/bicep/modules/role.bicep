// Web アプリの作成後に、ストレージのスコープでロールを割り当てる（生成版は割り当てがなかった）
param storageAccountName string
param principalId string
@description('Storage Blob Data Contributor のロール定義 ID（check.sh が名前から引いて渡す）')
param roleDefinitionId string

resource sa 'Microsoft.Storage/storageAccounts@2025-06-01' existing = {
  name: storageAccountName
}

resource ra 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(sa.id, principalId, roleDefinitionId)
  scope: sa
  properties: {
    principalId: principalId
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', roleDefinitionId)
    principalType: 'ServicePrincipal'
  }
}
