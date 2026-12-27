# 各プロファイルの名前を Traffic Manager の権威 DNS に直接問い合わせ、返ったエンドポイントを A/B で表示する
# 使い方: powershell -NoProfile -File test.ps1 [-Count 40]
param([int]$Count = 40, [string]$Only = '')
$envj = Get-Content (Join-Path $PSScriptRoot 'env.json') -Raw -Encoding utf8 | ConvertFrom-Json
$ns = 'tm1.dns-tm.com'
$map = @{ $envj.a.host = 'A'; $envj.b.host = 'B'; $envj.a.ip = 'A'; $envj.b.ip = 'B' }
function Ask($fqdn, $server) {
  try {
    $r = Resolve-DnsName $fqdn -Server $server -DnsOnly -QuickTimeout -ErrorAction Stop
    $hit = @($r | Where-Object { $_.Section -eq 'Answer' } | ForEach-Object {
      if ($_.Type -eq 'CNAME') { $map[$_.NameHost] } elseif ($_.Type -eq 'A') { $map[$_.IPAddress] } } | Where-Object { $_ })
    if ($hit.Count -eq 0) { '（答えなし）' } else { ($hit | Sort-Object -Unique) -join '+' }
  } catch { '（答えなし: ' + $_.Exception.Message.Split("`n")[0] + '）' }
}
$profiles = 'priority','weighted','performance','geographic','multivalue','subnet'
if ($Only) { $profiles = $Only.Split(',') }
foreach ($p in $profiles) {
  $fqdn = "tm-$p-$($envj.sfx).trafficmanager.net"
  $n = if ($p -eq 'weighted') { $Count } else { 1 }
  $res = 1..$n | ForEach-Object { Ask $fqdn $ns }
  $sum = ($res | Group-Object | Sort-Object Name | ForEach-Object { "$($_.Name)=$($_.Count)" }) -join ' '
  $via = Ask $fqdn '8.8.8.8'
  '{0,-11} 権威に直接({1}回): {2} ／ 8.8.8.8 経由: {3}' -f $p, $n, $sum, $via
}
