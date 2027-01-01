param($Request, $TriggerMetadata)
# ?sleep=秒 で待ってから返す。ログのレベルの確認用に Information と Warning を1行ずつ書く
$s = [int]($Request.Query.sleep ?? 0)
Write-Information "hello-info sleep=$s"
Write-Warning "hello-warn sleep=$s"
if ($s -gt 0) { Start-Sleep -Seconds $s }
Push-OutputBinding -Name Response -Value ([HttpResponseContext]@{ StatusCode = 200; Body = "done after $s s" })
