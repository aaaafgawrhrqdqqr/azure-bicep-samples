# la-protected-tables

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics の保護されたテーブルで機密ログを閉じる」で使ったスクリプトと KQL です。

- 記事：https://taiyakiman1125.com/archives/6924

## 前提

- Azure CLI（`az login` 済み。リソース グループ、ロールの割り当てを作れる権限。記事の検証ではサブスクリプションの所有者）
- bash と python3、curl（Windows は Git Bash で確認しました）
- 読ませる側のユーザー（ほかに Azure のロールを持たないテスト ユーザー）。UPN を環境変数に入れておきます。

```bash
export TARGET_UPN=<読ませるユーザーの UPN>
```

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | rg-pt-demo、law-pt、テーブル Secret_CL と Normal_CL、DCR dcr-pt を作る |
| 2 | `bash send.sh` | 2 つのテーブルに 10 件ずつ送る |
| 3 | `bash assign-reader.sh` | 読ませるユーザーに Log Analytics Data Reader（条件なし）を割り当てる |
| 4 | ポータル：読ませるユーザーで「ログ」 | 保護する前は 2 つとも読めることを確かめる |
| 5 | ポータル：「テーブル」⇒ Secret_CL の「...」⇒「テーブルの管理」 | 「テーブルの保護」を「保護」にして保存する |
| 6 | ポータル：読ませるユーザーで「ログ」 | Secret_CL だけ返らなくなることを確かめる（記事では約 10 分かかった） |
| 7 | ポータル：「アクセス制御 (IAM)」 | 読ませるユーザーに Privileged Monitoring Data Reader を割り当てる（記事の検証では、2 時間たっても読めなかった） |

- `send.sh` は Logs Ingestion API でテスト データを送ります。自分への Monitoring Metrics Publisher の割り当てが効くまで 403 になることがあるので、数分おいて送り直してください。新しいテーブルへの初回の取り込みは 10 分ほどかかります。
- `q.sh "<KQL>"` は、実行した人（管理者）の権限で Query API を呼びます。読ませるユーザーの見え方は、そのユーザーでポータルの「ログ」を開いて `queries.kql` のクエリを実行して確かめます。
- ロールの割り当てや設定を変えてから結果が変わるまで、10〜15 分ほどかかることがあります。
- CLI で保護するときは、api-version 2026-03-01 を使います（`la-protected-custom-role/protect.sh`）。2025-02-01 では反映されませんでした。

## 片付け

```bash
az group delete -n rg-pt-demo --yes
```
