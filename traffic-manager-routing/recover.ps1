# A を戻し、地理的プロファイルの ep-a を無効にする。答えが変わるまでの時間を測る
param([int]$MaxSec = 300)
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$envj = Get-Content (Join-Path $PSScriptRoot 'env.json') -Raw -Encoding utf8 | ConvertFrom-Json
$f = Join-Path $env:TEMP "index-$($envj.a.n).html"
az storage blob upload --account-name $envj.a.n -c '$web' -n index.html -f $f --content-type 'text/html; charset=utf-8' --overwrite --auth-mode key -o none 2>$null
"戻した $(Get-Date -Format HH:mm:ss)"
az network traffic-manager endpoint update -g rg-tmroute-demo --profile-name tm-geographic -n ep-a --type externalEndpoints --endpoint-status Disabled -o none
$t0 = Get-Date
"geo ep-a 無効 $($t0.ToString('HH:mm:ss'))"
while (((Get-Date) - $t0).TotalSeconds -lt $MaxSec) {
  $st = az network traffic-manager endpoint show -g rg-tmroute-demo --profile-name tm-priority -n ep-a --type externalEndpoints --query endpointMonitorStatus -o tsv
  $dns = & (Join-Path $PSScriptRoot 'test.ps1') -Count 10 | ForEach-Object { ($_ -split ' ／ ')[0] -replace '\s+権威に直接\(\d+回\): ', '=' }
  $sec = [int]((Get-Date) - $t0).TotalSeconds
  "{0,4}秒 ep-a={1} | {2}" -f $sec, $st, ($dns -join ' | ')
  if ($st -eq 'Online' -and ($dns -join ' ') -match 'priority=A=1') { break }
  Start-Sleep 8
}
