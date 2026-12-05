# 公式の ASR デモのテスト ファイルを 1 つ実行し、イベント 1121（ブロック）／1122（監査）を読む
# 出典：Microsoft Learn「攻撃面の縮小 (ASR) ルールのデモンストレーション」
# az vm run-command invoke --scripts @asr-test.ps1 --parameters Rule=obfuscated のように実行する
# - ダウンロード先だけをウイルス対策の除外にし、実行は除外していないフォルダーにコピーしてから行う（公式の手順どおり）
# - 終わったら除外とファイルを消す
param([ValidateSet('obfuscated', 'scriptinternet')][string]$Rule = 'obfuscated')
$files = @{
  obfuscated     = 'TestFile_ScriptObfuscatedContent_5BEB7EFE-FD9A-4556-801D-275E5FFC04CC.js'  # allow-guid
  scriptinternet = 'TestFile_ScriptInternetContent_D3E037E1-3EB8-44C8-A917-57927947596D.js'  # allow-guid
}
$name = $files[$Rule]
$dl = 'C:\asrdemo-dl'; $run = 'C:\asrtest'
New-Item -ItemType Directory -Force $dl, $run | Out-Null
Add-MpPreference -ExclusionPath $dl
try {
  Invoke-WebRequest -UseBasicParsing -Uri "https://demo.wd.microsoft.com/Content/$name" -OutFile "$dl\$name"
  Copy-Item "$dl\$name" "$run\$name" -Force
  $t0 = Get-Date
  'start=' + $t0.ToUniversalTime().ToString('HH:mm:ss') + 'Z file=' + $name
  $pr = Start-Process -FilePath "$env:WINDIR\System32\cscript.exe" -ArgumentList '//nologo', "$run\$name" -PassThru -WindowStyle Hidden
  Start-Sleep 20
  if (-not $pr.HasExited) { Stop-Process -Id $pr.Id -Force -ErrorAction SilentlyContinue }
  'cscript exit=' + $pr.ExitCode
  Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1121, 1122; StartTime = $t0.AddSeconds(-5) } -ErrorAction SilentlyContinue |
    ForEach-Object { "Id=$($_.Id) Time=$($_.TimeCreated.ToUniversalTime().ToString('HH:mm:ss'))Z"; ($_.Message -split "`n" | Select-Object -First 14) -join ' / ' }
} finally {
  Remove-MpPreference -ExclusionPath $dl
  Remove-Item -Recurse -Force $dl, $run -ErrorAction SilentlyContinue
}
