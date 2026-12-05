// ④ Grafana を使用したダッシュボード（Microsoft.Dashboard/dashboards）をコードで作る
//    ポータルの「エクスポート」⇒「ARM テンプレートとしてエクスポート」と同じ 2 つのリソース（本体と定義）
param dashboardName string = 'storage-demo-code'
param storageAccountName string
param location string = resourceGroup().location

resource st 'Microsoft.Storage/storageAccounts@2023-05-01' existing = {
  name: storageAccountName
}

var definition = {
  title: dashboardName
  schemaVersion: 39
  time: { from: 'now-6h', to: 'now' }
  panels: [
    {
      id: 1
      type: 'timeseries'
      title: 'Blob トランザクション（API 別）'
      gridPos: { h: 8, w: 12, x: 0, y: 0 }
      datasource: { type: 'grafana-azure-monitor-datasource' }
      targets: [
        {
          refId: 'A'
          queryType: 'Azure Monitor'
          subscription: subscription().subscriptionId
          azureMonitor: {
            resources: [ { subscription: subscription().subscriptionId, resourceGroup: resourceGroup().name, metricNamespace: 'microsoft.storage/storageaccounts/blobservices', resourceName: '${st.name}/default', region: location } ]
            metricNamespace: 'microsoft.storage/storageaccounts/blobservices'
            metricName: 'Transactions'
            aggregation: 'Total'
            timeGrain: 'auto'
            dimensionFilters: [ { dimension: 'ApiName', operator: 'eq', filters: [] } ]
          }
        }
      ]
    }
  ]
}

resource dash 'Microsoft.Dashboard/dashboards@2025-09-01-preview' = {
  name: dashboardName
  location: location
  tags: { GrafanaDashboardResourceType: 'Azure Monitor' }
  properties: {}
}

resource def 'Microsoft.Dashboard/dashboards/dashboardDefinitions@2025-09-01-preview' = {
  parent: dash
  name: 'default'
  properties: {
    serializedData: string(definition)
  }
}

output dashboardId string = dash.id
