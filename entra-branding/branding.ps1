# 会社のブランド（既定のサインイン エクスペリエンス）を Microsoft Graph で読む・ロゴとカスタム CSS を送る・元に戻す
# 例: .\branding.ps1 -Mode show
#     .\branding.ps1 -Mode logo -File .\banner.png      # バナー ロゴ（245x36、50KB まで）
#     .\branding.ps1 -Mode css  -File .\test.css        # カスタム CSS（送れるかどうかを試す）
#     .\branding.ps1 -Mode reset                        # 文言・色・ロゴ・CSS を消す
# 前提: az login 済み、組織ブランド管理者以上のロール
param([Parameter(Mandatory)][ValidateSet('show', 'logo', 'css', 'reset')][string]$Mode, [string]$File)
$ErrorActionPreference = 'Stop'
$tid = az account show --query tenantId -o tsv
$tok = az account get-access-token --resource-type ms-graph --query accessToken -o tsv
$h = @{ Authorization = "Bearer $tok" }
$base = "https://graph.microsoft.com/v1.0/organization/$tid/branding"
switch ($Mode) {
  'show' {
    $r = Invoke-RestMethod -Headers $h -Uri "$base`?`$select=signInPageText,usernameHintText,backgroundColor,bannerLogoRelativeUrl,customCSSRelativeUrl"
    $r | Select-Object signInPageText, usernameHintText, backgroundColor, @{n = 'bannerLogo'; e = { [bool]$_.bannerLogoRelativeUrl } }, @{n = 'customCSS'; e = { [bool]$_.customCSSRelativeUrl } } | Format-List
  }
  # az rest --body @file は画像を壊して送るため（"The image provided is not of a valid format."）、-InFile で送る
  'logo' { Invoke-RestMethod -Method Put -Headers $h -Uri "$base/localizations/0/bannerLogo" -ContentType 'image/png' -InFile $File; 'logo: OK' }
  'css' {
    try { Invoke-RestMethod -Method Put -Headers $h -Uri "$base/localizations/0/customCSS" -ContentType 'text/css' -InFile $File; 'css: OK' }
    catch { 'css: NG ' + $_.ErrorDetails.Message }
  }
  'reset' {
    # 画像と CSS は、中身を空にして送ると消える（Content-Type はそれぞれの形式に合わせる）
    Invoke-RestMethod -Method Put -Headers $h -Uri "$base/localizations/0/bannerLogo" -ContentType 'image/png' -Body ([byte[]]@()) | Out-Null
    Invoke-RestMethod -Method Put -Headers $h -Uri "$base/localizations/0/customCSS" -ContentType 'text/css' -Body ([byte[]]@()) | Out-Null
    $b = '{"signInPageText":null,"usernameHintText":null,"backgroundColor":null}'
    Invoke-RestMethod -Method Patch -Headers $h -Uri $base -ContentType 'application/json; charset=utf-8' -Body ([Text.Encoding]::UTF8.GetBytes($b)) | Out-Null
    'reset: OK'
  }
}
