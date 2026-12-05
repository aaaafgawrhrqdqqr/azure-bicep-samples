# VM に届いている ASR ルールとモードを一覧にする（公式のトラブルシューティングのコマンドに名前を足したもの）
# Action：0=オフ 1=ブロック 2=監査 6=警告
$names = @{
  '5beb7efe-fd9a-4556-801d-275e5ffc04cc' = 'Block execution of potentially obfuscated scripts'  # allow-guid
  'd3e037e1-3eb8-44c8-a917-57927947596d' = 'Block JavaScript or VBScript from launching downloaded executable content'  # allow-guid
  'd1e49aac-8f56-4280-b9ba-993a6d77406c' = 'Block process creations originating from PSExec and WMI commands'  # allow-guid
  '9e6c4e1f-7d60-472f-ba1a-a39ef669e4b2' = 'Block credential stealing from LSASS'  # allow-guid
  '56a863a9-875e-4185-98a7-b882c64b5ce5' = 'Block abuse of exploited vulnerable signed drivers'  # allow-guid
  'e6db77e5-3df2-4cf1-b95a-636979351e5b' = 'Block persistence through WMI event subscription'  # allow-guid
}
$p = Get-MpPreference
0..([math]::Min($p.AttackSurfaceReductionRules_Ids.Count, $p.AttackSurfaceReductionRules_Actions.Count) - 1) | ForEach-Object {
  $id = $p.AttackSurfaceReductionRules_Ids[$_].ToLower()
  [pscustomobject]@{ Id = $id; Action = $p.AttackSurfaceReductionRules_Actions[$_]; Name = $names[$id] }
} | Format-Table -AutoSize
(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
