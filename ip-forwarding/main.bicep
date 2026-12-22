// IP転送（NICとOS）の検証用：送信元VM、NVA、宛先VMの3台とルートテーブル
param location string = resourceGroup().location
param sshPublicKey string
param size string = 'Standard_B1s'


var nvaIp = '10.81.2.4'

resource rtA 'Microsoft.Network/routeTables@2024-05-01' = {
  name: 'rt-a'
  location: location
  properties: {
    routes: [ { name: 'to-b', properties: { addressPrefix: '10.81.3.0/24', nextHopType: 'VirtualAppliance', nextHopIpAddress: nvaIp } } ]
  }
}

resource rtB 'Microsoft.Network/routeTables@2024-05-01' = {
  name: 'rt-b'
  location: location
  properties: {
    routes: [ { name: 'to-a', properties: { addressPrefix: '10.81.1.0/24', nextHopType: 'VirtualAppliance', nextHopIpAddress: nvaIp } } ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2024-05-01' = {
  name: 'vnet-ipfw'
  location: location
  properties: {
    addressSpace: { addressPrefixes: [ '10.81.0.0/16' ] }
    subnets: [
      { name: 'snet-a', properties: { addressPrefix: '10.81.1.0/24', routeTable: { id: rtA.id } } }
      { name: 'snet-nva', properties: { addressPrefix: '10.81.2.0/24' } }
      { name: 'snet-b', properties: { addressPrefix: '10.81.3.0/24', routeTable: { id: rtB.id } } }
    ]
  }
}

var vms = [
  { name: 'vm-a', subnet: 0, ip: '10.81.1.4' }
  { name: 'vm-nva', subnet: 1, ip: nvaIp }
  { name: 'vm-b', subnet: 2, ip: '10.81.3.4' }
]

resource nic 'Microsoft.Network/networkInterfaces@2024-05-01' = [for v in vms: {
  name: 'nic-${v.name}'
  location: location
  properties: {
    enableIPForwarding: false
    ipConfigurations: [ {
      name: 'ipconfig1'
      properties: {
        privateIPAllocationMethod: 'Static'
        privateIPAddress: v.ip
        subnet: { id: vnet.properties.subnets[v.subnet].id }
      }
    } ]
  }
}]

resource vm 'Microsoft.Compute/virtualMachines@2024-07-01' = [for (v, i) in vms: {
  name: v.name
  location: location
  properties: {
    hardwareProfile: { vmSize: size }
    osProfile: {
      computerName: v.name
      adminUsername: 'azureuser'
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: { publicKeys: [ { path: '/home/azureuser/.ssh/authorized_keys', keyData: sshPublicKey } ] }
      }
    }
    storageProfile: {
      imageReference: { publisher: 'Canonical', offer: 'ubuntu-24_04-lts', sku: 'server', version: 'latest' }
      osDisk: { createOption: 'FromImage', deleteOption: 'Delete', managedDisk: { storageAccountType: 'Standard_LRS' } }
    }
    networkProfile: { networkInterfaces: [ { id: nic[i].id, properties: { deleteOption: 'Delete' } } ] }
  }
}]
