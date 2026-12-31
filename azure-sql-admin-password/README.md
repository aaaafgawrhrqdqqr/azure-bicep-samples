# SQL Databaseの管理者パスワードのリセット（検証用）

記事：https://taiyakiman1125.com/archives/13046

## 手順
パスワードはスクリプトの中で作り、`PWDIR` のフォルダーのファイル（pw1〜pw4）にだけ置く。画面には出さない。
```bash
export PWDIR=/path/to/private-folder
```
1. `create.sh` … rg-sqlpw-demo（東日本）に論理サーバー（データベースなし）と、自分の IP だけ通すファイアウォール規則を作る。
2. `connect.py` … SQL 認証で master につなぐ（ODBC の「SQL Server」ドライバー、pyodbc）。
3. `reset.sh` … `az sql server update -p` でパスワードを変え、古い・新しいパスワードで 5 秒おきにつなぐ。
4. `tries.sh` … つないだままの接続、弱いパスワード、ログイン名の変更（REST PATCH）を試す。
5. `entraonly.sh` … 自分を Microsoft Entra 管理者にし、Entra のみの認証をオンにして、SQL 認証とパスワード変更を試す。
6. `disable.sh` … Entra のみの認証をオフに戻し、SQL 認証とパスワード変更を試す。

## 片付け
```bash
az group delete -n rg-sqlpw-demo --yes
```
PWDIR のパスワードのファイルも消す。

## 費用の目安
データベースを作らない論理サーバーは無料。
