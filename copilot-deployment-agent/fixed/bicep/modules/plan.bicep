param location string = resourceGroup().location
param planName string = 'asp-rg-dp-demo'
@allowed(['F1', 'B1'])
param skuName string = 'F1'

// Linux のプランは kind: 'linux' と reserved: true が要る（生成版は Windows のプランになっていた）
resource plan 'Microsoft.Web/serverfarms@2025-03-01' = {
  name: planName
  location: location
  kind: 'linux'
  sku: {
    name: skuName
  }
  properties: {
    reserved: true
  }
}

output id string = plan.id
