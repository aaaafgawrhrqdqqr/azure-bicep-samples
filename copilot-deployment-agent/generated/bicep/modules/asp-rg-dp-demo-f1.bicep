param location string = resourceGroup().location

param serverFarmName string = 'asp-rg-dp-demo-f1'

resource appServicePlan 'Microsoft.Web/serverfarms@2025-03-01' = {
  name: serverFarmName
  location: location
  kind: 'app'
  sku: {
    name: 'F1'
    tier: 'Free'
    capacity: 1
  }
  properties: {
    reserved: false
  }
  tags: {}
}

output id string = appServicePlan.id
output name string = appServicePlan.name