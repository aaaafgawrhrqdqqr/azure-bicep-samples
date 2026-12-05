# VM の中の状態を確かめる（az vm run-command invoke --scripts @check-device.ps1 で実行する）
# Entra 参加、Intune 登録、Defender for Endpoint のオンボード、ウイルス対策のバージョンを 1 回で見る。
$ds = dsregcmd /status
($ds | Select-String 'AzureAdJoined|DeviceAuthStatus|TenantName') -replace '\s+', ' '
$enr = Get-ChildItem HKLM:\SOFTWARE\Microsoft\Enrollments -ErrorAction SilentlyContinue |
  Get-ItemProperty | Where-Object { $_.ProviderID -eq 'MS DM Server' }
'IntuneEnrollmentState=' + ($enr.EnrollmentState -join ',')
$s = Get-Service Sense -ErrorAction SilentlyContinue
'Sense=' + $s.Status + '/' + $s.StartType
'OnboardingState=' + (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows Advanced Threat Protection\Status' -ErrorAction SilentlyContinue).OnboardingState
'MsSenseDllVersion=' + (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows Advanced Threat Protection\Status' -ErrorAction SilentlyContinue).MsSenseDllVersion
$m = Get-MpComputerStatus
'AMProductVersion=' + $m.AMProductVersion + ' AMRunningMode=' + $m.AMRunningMode + ' RealTime=' + $m.RealTimeProtectionEnabled + ' Behavior=' + $m.BehaviorMonitorEnabled
'DeviceControlState=' + $m.DeviceControlState + ' DeviceControlPoliciesLastUpdated=' + $m.DeviceControlPoliciesLastUpdated
'MpDlpService=' + (Get-Service MpDlpService -ErrorAction SilentlyContinue).Status
(Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
