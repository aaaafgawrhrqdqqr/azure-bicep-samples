// エントリ ポイント：モジュールを呼び出して環境を組み立てる
metadata description = 'Bicep の書き方のサンプル（ストレージ アカウントと仮想ネットワーク）'

targetScope = 'resourceGroup'

import { environmentType, containerType, resourceName } from 'shared/types.bicep'

// ---------- パラメーター（環境ごとに変わるものだけ） ----------
@description('アプリの短い名前（英小文字 3〜8 文字）')
@minLength(3)
@maxLength(8)
param appName string

@description('環境')
param environment environmentType

@description('場所（既定はリソース グループと同じ）')
param location string = resourceGroup().location

@description('仮想ネットワークを作るか')
param deployNetwork bool = false

@description('作るコンテナー')
param containers containerType[] = [
  { name: 'data' }
]

// ---------- 変数（式はここにまとめる） ----------
var isProd = environment == 'prod'
var storageSku = isProd ? 'Standard_ZRS' : 'Standard_LRS'
// ストレージ アカウント名は「-」が使えず 24 文字までなので、専用に組み立てる
var storageAccountName = take('st${appName}${environment}${uniqueString(resourceGroup().id)}', 24)
var commonTags = {
  app: appName
  env: environment
  managedBy: 'bicep'
}

// ---------- モジュール ----------
module storage 'modules/storage.bicep' = {
  name: 'storage'
  params: {
    storageAccountName: storageAccountName
    location: location
    skuName: storageSku
    containers: containers
    tags: commonTags
  }
}

// 条件付きのモジュール：deployNetwork が true のときだけ作る
module network 'modules/network.bicep' = if (deployNetwork) {
  name: 'network'
  params: {
    vnetName: resourceName('vnet', appName, environment, resourceGroup().id)
    location: location
    addressPrefix: '10.20.0.0/16'
    subnets: [
      { name: 'snet-app', prefix: '10.20.1.0/24' }
      { name: 'snet-data', prefix: '10.20.2.0/24' }
    ]
    tags: commonTags
  }
}

// ---------- 出力 ----------
output storageAccountName string = storageAccountName
output blobEndpoint string = storage.outputs.blobEndpoint
output vnetId string = deployNetwork ? network!.outputs.vnetId : ''
