# DLP の検証用ファイルを作る（az vm run-command invoke --scripts @make-testfile.ps1）
# 中身は決済サービスが公開しているテスト用のカード番号で、実在のカードではない。
# エンドポイント DLP はファイルの作成・変更のたびに分類するので、作るだけで評価の対象になる。
$dir = 'C:\Users\Public\Documents\dlp-test'
New-Item -ItemType Directory -Force $dir | Out-Null
$body = @'
Credit card list (test data)
Visa 4111 1111 1111 1111 expiry 12/29
Mastercard 5555 5555 5555 4444 expiry 11/28
Visa 4012 8888 8888 1881 expiry 10/27
'@
Set-Content -Path "$dir\cards.txt" -Value $body -Encoding UTF8
Set-Content -Path "$dir\plain.txt" -Value 'This file has no sensitive data.' -Encoding UTF8
Get-ChildItem $dir | Select-Object Name, Length, LastWriteTimeUtc | Format-Table -AutoSize
