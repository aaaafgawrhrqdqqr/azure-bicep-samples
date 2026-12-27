# Traffic Manager のルーティング方法を 6 種類並べて確かめる環境を作る
# 使い方: powershell -NoProfile -File create.ps1
# 片付け: az group delete -n rg-tmroute-demo --yes
$ErrorActionPreference = 'Stop'
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
$rg = 'rg-tmroute-demo'
$sfx = -join ((97..122) | Get-Random -Count 6 | ForEach-Object { [char]$_ })
$exp = (Get-Date).AddDays(1).ToString('yyyy-MM-dd')
az group create -n $rg -l japaneast --tags expires=$exp -o none

# 配信元: 東日本と米国西部 2 の Storage 静的 Web サイト（HTTP も受ける）
$sites = @(@{n="sttma$sfx"; l='japaneast'; label='A（東日本）'}, @{n="sttmb$sfx"; l='westus2'; label='B（米国西部2）'})
foreach ($s in $sites) {
  az storage account create -g $rg -n $s.n -l $s.l --sku Standard_LRS --kind StorageV2 --https-only false --min-tls-version TLS1_2 -o none
  az storage blob service-properties update --account-name $s.n --static-website --index-document index.html --auth-mode key -o none
  $f = Join-Path $env:TEMP "index-$($s.n).html"
  Set-Content -Path $f -Value "<h1>$($s.label)</h1>" -Encoding utf8
  az storage blob upload --account-name $s.n -c '$web' -n index.html -f $f --content-type 'text/html; charset=utf-8' --overwrite --auth-mode key -o none
  $s.host = (az storage account show -g $rg -n $s.n --query "primaryEndpoints.web" -o tsv).Replace('https://','').TrimEnd('/')
  $s.ip = (Resolve-DnsName $s.host -Type A -DnsOnly | Where-Object { $_.Type -eq 'A' } | Select-Object -First 1).IPAddress
}
$a = $sites[0]; $b = $sites[1]

function New-Prof($name, $method, $extra) {
  $args1 = @('network','traffic-manager','profile','create','-g',$rg,'-n',$name,'--routing-method',$method,'--unique-dns-name',"$name-$sfx",'--ttl','60','--protocol','HTTP','--port','80','--path','/index.html','-o','none') + $extra
  & az @args1
}
function New-Ep($prof, $name, $target, $extra) {
  $args1 = @('network','traffic-manager','endpoint','create','-g',$rg,'--profile-name',$prof,'-n',$name,'--type','externalEndpoints','--target',$target,'-o','none') + $extra
  & az @args1
}

# 1 優先順位
New-Prof 'tm-priority' 'Priority' @()
New-Ep 'tm-priority' 'ep-a' $a.host @('--priority','1')
New-Ep 'tm-priority' 'ep-b' $b.host @('--priority','2')
# 2 重み付け（A:B = 3:1）
New-Prof 'tm-weighted' 'Weighted' @()
New-Ep 'tm-weighted' 'ep-a' $a.host @('--weight','3')
New-Ep 'tm-weighted' 'ep-b' $b.host @('--weight','1')
# 3 パフォーマンス（外部エンドポイントは場所を指定する）
New-Prof 'tm-performance' 'Performance' @()
New-Ep 'tm-performance' 'ep-a' $a.host @('--endpoint-location','Japan East')
New-Ep 'tm-performance' 'ep-b' $b.host @('--endpoint-location','West US 2')
# 4 地理的（A=日本、B=北アメリカ。ほかの地域は割り当てなし）
New-Prof 'tm-geographic' 'Geographic' @()
New-Ep 'tm-geographic' 'ep-a' $a.host @('--geo-mapping','JP')
New-Ep 'tm-geographic' 'ep-b' $b.host @('--geo-mapping','GEO-NA')
# 5 複数値（IP アドレスだけ。プローブの Host ヘッダーは配信元の名前にする）
New-Prof 'tm-multivalue' 'MultiValue' @('--max-return','2')
New-Ep 'tm-multivalue' 'ep-a' $a.ip @('--custom-headers',"host=$($a.host)")
New-Ep 'tm-multivalue' 'ep-b' $b.ip @('--custom-headers',"host=$($b.host)")
# 6 サブネット（自分のグローバル IP を B に。A はフォールバック）
$myip = (Invoke-RestMethod -Uri 'https://api.ipify.org').Trim()
New-Prof 'tm-subnet' 'Subnet' @()
New-Ep 'tm-subnet' 'ep-a' $a.host @()
New-Ep 'tm-subnet' 'ep-b' $b.host @('--subnets',"$myip`:32")

@{ sfx=$sfx; a=$a; b=$b } | ConvertTo-Json -Depth 3 | Set-Content (Join-Path $PSScriptRoot 'env.json') -Encoding utf8
'作成完了 ' + (Get-Date -Format 'HH:mm:ss')
