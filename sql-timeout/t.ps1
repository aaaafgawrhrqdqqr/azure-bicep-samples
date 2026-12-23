param([Parameter(Mandatory)][string]$Mode, [int]$ConnectTimeout = 15, [int]$CommandTimeout = 30, [int]$Delay = 35)
# SQL Database のタイムアウトを試す（.NET Framework の System.Data.SqlClient、Entra のトークンで接続）
$ErrorActionPreference = 'Stop'
$sv = (Get-Content "$PSScriptRoot\server.txt").Trim()
$token = (az account get-access-token --resource https://database.windows.net/ --query accessToken -o tsv)
function New-Conn([int]$ct) {
  $c = New-Object System.Data.SqlClient.SqlConnection("Server=tcp:$sv.database.windows.net,1433;Database=sqldb-to;Encrypt=True;Pooling=false;Connect Timeout=$ct")
  $c.AccessToken = $token
  return $c
}
function Show-Err($e, $sw) {
  $x = $e.Exception
  while ($x -and -not ($x -is [System.Data.SqlClient.SqlException])) { $x = $x.InnerException }
  if ($x) { "{0:N1}s  NG  Number={1}  {2}" -f $sw.Elapsed.TotalSeconds, $x.Number, ($x.Message -split "`r?`n")[0] }
  else { "{0:N1}s  NG  {1}" -f $sw.Elapsed.TotalSeconds, $e.Exception.Message }
}
switch ($Mode) {
  'open' {   # 接続だけ（一時停止中の DB に Connect Timeout を変えて試す）
    $c = New-Conn $ConnectTimeout; $sw = [Diagnostics.Stopwatch]::StartNew()
    try { $c.Open(); "{0:N1}s  OK  Connect Timeout={1}" -f $sw.Elapsed.TotalSeconds, $ConnectTimeout; $c.Close() } catch { Show-Err $_ $sw }
  }
  'wait' {   # WAITFOR で $Delay 秒待つクエリを CommandTimeout で打つ
    $c = New-Conn 60; $c.Open()
    $cmd = $c.CreateCommand(); $cmd.CommandText = "WAITFOR DELAY '00:00:$('{0:D2}' -f $Delay)'; SELECT 1"
    if ($CommandTimeout -ge 0) { $cmd.CommandTimeout = $CommandTimeout }
    "CommandTimeout={0}  WAITFOR {1}s" -f $cmd.CommandTimeout, $Delay
    $sw = [Diagnostics.Stopwatch]::StartNew()
    try { [void]$cmd.ExecuteScalar(); "{0:N1}s  OK" -f $sw.Elapsed.TotalSeconds } catch { Show-Err $_ $sw }
    $c.Close()
  }
  'block' {  # 別の接続が行ロックを持ったまま、SELECT を CommandTimeout で待たせる
    $a = New-Conn 60; $a.Open(); $b = New-Conn 60; $b.Open(); $m = New-Conn 60; $m.Open()
    $q = $a.CreateCommand(); $q.CommandText = "IF OBJECT_ID('dbo.t') IS NULL CREATE TABLE dbo.t(id int PRIMARY KEY, v int); IF NOT EXISTS(SELECT 1 FROM dbo.t) INSERT dbo.t VALUES(1,0); BEGIN TRAN; UPDATE dbo.t SET v=v+1 WHERE id=1"; [void]$q.ExecuteNonQuery()
    $bs = $b.CreateCommand(); $bs.CommandText = 'SELECT @@SPID'; $spid = $bs.ExecuteScalar()
    $bq = $b.CreateCommand(); $bq.CommandText = $(if ($Delay -eq 1) { 'SELECT v FROM dbo.t WHERE id=1' } else { 'UPDATE dbo.t SET v=v+10 WHERE id=1' }); $bq.CommandTimeout = $CommandTimeout
    $rc = $m.CreateCommand(); $rc.CommandText = "SELECT is_read_committed_snapshot_on FROM sys.databases WHERE name=DB_NAME()"
    "is_read_committed_snapshot_on={0}" -f $rc.ExecuteScalar()
    "CommandTimeout={0}  ロックを持つ接続あり  待たされる側 session_id={1}  {2}" -f $CommandTimeout, $spid, $bq.CommandText
    $task = $bq.ExecuteScalarAsync(); $sw = [Diagnostics.Stopwatch]::StartNew()
    Start-Sleep -Seconds 2
    $mq = $m.CreateCommand(); $mq.CommandText = "SELECT r.session_id, r.status, r.wait_type, r.wait_time, r.blocking_session_id FROM sys.dm_exec_requests r WHERE r.session_id=$spid"
    $rd = $mq.ExecuteReader(); while ($rd.Read()) { "  実行中の要求: session_id={0} status={1} wait_type={2} wait_time={3}ms blocking_session_id={4}" -f $rd[0], $rd[1], $rd[2], $rd[3], $rd[4] }; $rd.Close()
    try { [void]$task.GetAwaiter().GetResult(); "{0:N1}s  OK" -f $sw.Elapsed.TotalSeconds } catch { Show-Err $_ $sw }
    $q2 = $a.CreateCommand(); $q2.CommandText = 'ROLLBACK'; [void]$q2.ExecuteNonQuery()
    $a.Close(); $b.Close(); $m.Close()
  }
  'resume' { # 一時停止中の DB に、つながるまで 10 秒おきに接続する
    $t0 = [Diagnostics.Stopwatch]::StartNew()
    for ($i = 1; $i -le 20; $i++) {
      $c = New-Conn $ConnectTimeout; $sw = [Diagnostics.Stopwatch]::StartNew()
      try { $c.Open(); "#{0} 開始+{1:N0}s  {2:N1}s  OK  Connect Timeout={3}" -f $i, ($t0.Elapsed.TotalSeconds - $sw.Elapsed.TotalSeconds), $sw.Elapsed.TotalSeconds, $ConnectTimeout; $c.Close(); break }
      catch { "#{0} 開始+{1:N0}s  {2}" -f $i, ($t0.Elapsed.TotalSeconds - $sw.Elapsed.TotalSeconds), (Show-Err $_ $sw) }
      Start-Sleep -Seconds 10
    }
  }
  'state' {
    az sql db show -g rg-sqlto-demo -s $sv -n sqldb-to --query "{status:status,autoPauseDelay:autoPauseDelay,useFreeLimit:useFreeLimit}" -o tsv
  }
}
