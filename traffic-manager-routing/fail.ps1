# A の index.html を消してプローブを失敗させ、状態と DNS の答えが変わるまでの時間を測る
param([int]$MaxSec = 360)
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$envj = Get-Content (Join-Path $PSScriptRoot 'env.json') -Raw -Encoding utf8 | ConvertFrom-Json
az storage blob delete --account-name $envj.a.n -c '$web' -n index.html --auth-mode key -o none 2>$null
$t0 = Get-Date
"削除 $($t0.ToString('HH:mm:ss'))"
while (((Get-Date) - $t0).TotalSeconds -lt $MaxSec) {
  $st = az network traffic-manager endpoint show -g rg-tmroute-demo --profile-name tm-priority -n ep-a --type externalEndpoints --query endpointMonitorStatus -o tsv
  $dns = & (Join-Path $PSScriptRoot 'test.ps1') -Count 10 | ForEach-Object { ($_ -split ' ／ ')[0] -replace '\s+権威に直接\(\d+回\): ', '=' }
  $sec = [int]((Get-Date) - $t0).TotalSeconds
  "{0,4}秒 ep-a={1} | {2}" -f $sec, $st, ($dns -join ' | ')
  if ($st -eq 'Degraded' -and ($dns -join ' ') -match 'priority=B=1') { break }
  Start-Sleep 10
}
