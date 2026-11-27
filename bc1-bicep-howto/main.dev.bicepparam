using 'main.bicep'

param appName = 'howto'
param environment = 'dev'
param deployNetwork = true
param containers = [
  { name: 'data' }
  { name: 'logs' }
]
