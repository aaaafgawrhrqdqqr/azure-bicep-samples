# SQL Databaseのタイムアウト（接続とコマンド）を確かめる

ブログ記事「SQL Databaseのタイムアウトとは｜Execution Timeout Expiredの原因」の検証に使ったファイルです。

| ファイル | 内容 |
|---|---|
| setup.sh | Entra認証だけのサーバーと、無料オファーのサーバーレスDB（GP_S_Gen5_2）を作る |
| t.ps1 | PowerShell 5.1（.NET FrameworkのSystem.Data.SqlClient）で、Entraのトークンを使って接続し、タイムアウトを試す |

```bash
az login
./setup.sh
```

```powershell
# 35秒かかるクエリを、既定（30秒）・60秒・0（制限なし）で打つ
.\t.ps1 -Mode wait -CommandTimeout -1 -Delay 35
.\t.ps1 -Mode wait -CommandTimeout 60 -Delay 35
.\t.ps1 -Mode wait -CommandTimeout 0  -Delay 35

# 別の接続が行を更新したまま、SELECT（-Delay 1）とUPDATEを5秒で待たせる
.\t.ps1 -Mode block -CommandTimeout 5 -Delay 1
.\t.ps1 -Mode block -CommandTimeout 5

# 60分以上何もせず一時停止させてから、10秒おきにつながるまで接続する
.\t.ps1 -Mode state
.\t.ps1 -Mode resume -ConnectTimeout 15
```

```bash
# 終わったら消す
az group delete -n rg-sqlto-demo --yes
```

無料オファーの範囲（月100,000 vCore秒）なら、DBの料金はかかりません。無料オファーのDBは、1つのサブスクリプションで10個までです。
