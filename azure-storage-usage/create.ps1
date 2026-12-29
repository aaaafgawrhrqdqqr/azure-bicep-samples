# Storage の使用量の確認方法の検証環境
# rg-stusage-demo に Storage アカウント 1 つ、コンテナー 2 つ（logs / images）を作り、大きさの違うファイルを入れる
$ErrorActionPreference = 'Stop'
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$rg = 'rg-stusage-demo'
$loc = 'japaneast'
$sa = $env:SA_NAME   # 例: stusage<数字>
if (-not $sa) { throw 'SA_NAME を設定してください' }

az group create -n $rg -l $loc --tags expires=2026-12-31 purpose=storage-usage-test -o none
az storage account create -g $rg -n $sa -l $loc --sku Standard_LRS --kind StorageV2 --min-tls-version TLS1_2 --allow-blob-public-access false -o none
# BLOB の論理的な削除（7 日）
az storage account blob-service-properties update -g $rg --account-name $sa --enable-delete-retention true --delete-retention-days 7 -o none

$key = az storage account keys list -g $rg -n $sa --query "[0].value" -o tsv
foreach ($c in 'logs','images') { az storage container create --account-name $sa --account-key $key -n $c -o none }

# テスト用のファイル（中身はランダム）
$dir = Join-Path $PSScriptRoot 'files'
New-Item -ItemType Directory -Force $dir | Out-Null
function New-RandFile($path, $mb) {
  $buf = New-Object byte[] (1MB); $r = New-Object Random
  $fs = [IO.File]::Create($path)
  for ($i = 0; $i -lt $mb; $i++) { $r.NextBytes($buf); $fs.Write($buf, 0, $buf.Length) }
  $fs.Close()
}
New-RandFile "$dir\app-01.log" 20
New-RandFile "$dir\app-02.log" 10
New-RandFile "$dir\photo-01.jpg" 8
New-RandFile "$dir\old-photo.jpg" 5

az storage blob upload --account-name $sa --account-key $key -c logs -f "$dir\app-01.log" -n app-01.log --no-progress -o none
az storage blob upload --account-name $sa --account-key $key -c logs -f "$dir\app-02.log" -n app-02.log --no-progress -o none
az storage blob upload --account-name $sa --account-key $key -c images -f "$dir\photo-01.jpg" -n photo-01.jpg --no-progress -o none
az storage blob upload --account-name $sa --account-key $key -c images -f "$dir\old-photo.jpg" -n old-photo.jpg --no-progress -o none
Write-Output "created $(Get-Date -Format 'HH:mm:ss')"
