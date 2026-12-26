# Front Door Standard：配信元のホスト ヘッダーを変えた2つの配信元グループと3つのルート（az rest、拡張機能なし）
param([string]$Rg = 'rg-fdhost-demo', [string]$App = 'app-fdhost-1226', [string]$Fd = 'fd-fdhost-demo', [string]$Ep = 'ep-fdhost-1226')
$ErrorActionPreference = 'Stop'
$sub = az account show --query id -o tsv
$base = "https://management.azure.com/subscriptions/$sub/resourceGroups/$Rg/providers/Microsoft.Cdn/profiles/$Fd"
$v = '?api-version=2024-02-01'
$appHost = "$App.azurewebsites.net"
$tmp = Join-Path $env:TEMP 'fdbody.json'
function PUT($url, $obj) {
  [IO.File]::WriteAllText($tmp, ($obj | ConvertTo-Json -Depth 10), (New-Object Text.UTF8Encoding($false)))
  $st = az rest --method put --url "$url$v" --body "@$tmp" --query 'properties.provisioningState' -o tsv
  for ($i = 0; $st -ne 'Succeeded' -and $i -lt 60; $i++) { Start-Sleep 5; $st = az rest --method get --url "$url$v" --query 'properties.provisioningState' -o tsv }
  "$($url.Split('/')[-1]) $st"
}
PUT $base @{ location = 'global'; sku = @{ name = 'Standard_AzureFrontDoor' } }
PUT "$base/afdEndpoints/$Ep" @{ location = 'global'; properties = @{ enabledState = 'Enabled' } }
$probe = @{ probePath = '/'; probeRequestType = 'HEAD'; probeProtocol = 'Https'; probeIntervalInSeconds = 100 }
$lb = @{ sampleSize = 4; successfulSamplesRequired = 3; additionalLatencyInMilliseconds = 50 }
foreach ($g in 'og-apphost', 'og-blank') {
  PUT "$base/originGroups/$g" @{ properties = @{ loadBalancingSettings = $lb; healthProbeSettings = $probe } }
}
# og-apphost：ホスト ヘッダー＝App Service の名前（ポータルの既定）。og-blank：ホスト ヘッダーを指定しない（受信ホスト名が届く）
PUT "$base/originGroups/og-apphost/origins/o1" @{ properties = @{ hostName = $appHost; originHostHeader = $appHost; httpPort = 80; httpsPort = 443; priority = 1; weight = 1000; enforceCertificateNameCheck = $true } }
PUT "$base/originGroups/og-blank/origins/o1" @{ properties = @{ hostName = $appHost; httpPort = 80; httpsPort = 443; priority = 1; weight = 1000; enforceCertificateNameCheck = $true } }
$routes = @(
  @{ n = 'r-apphost'; g = 'og-apphost'; p = '/a/*'; f = 'HttpsOnly' },
  @{ n = 'r-blank';   g = 'og-blank';   p = '/b/*'; f = 'HttpsOnly' },
  @{ n = 'r-http';    g = 'og-apphost'; p = '/c/*'; f = 'HttpOnly' }
)
foreach ($r in $routes) {
  PUT "$base/afdEndpoints/$Ep/routes/$($r.n)" @{ properties = @{
    originGroup = @{ id = "/subscriptions/$sub/resourceGroups/$Rg/providers/Microsoft.Cdn/profiles/$Fd/originGroups/$($r.g)" }
    supportedProtocols = @('Http', 'Https'); patternsToMatch = @($r.p); forwardingProtocol = $r.f
    linkToDefaultDomain = 'Enabled'; httpsRedirect = 'Disabled'; enabledState = 'Enabled' } }
}
az rest --method get --url "$base/afdEndpoints/$Ep$v" --query 'properties.hostName' -o tsv
