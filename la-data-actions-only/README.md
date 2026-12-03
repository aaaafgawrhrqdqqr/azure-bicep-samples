# la-data-actions-only

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics のデータ承認モードで閲覧者の読み取りを閉じる」で使ったスクリプトと KQL です。

- 記事：https://taiyakiman1125.com/archives/6946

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
| 1 | `bash create.sh` | rg-da-demo、law-da、テーブル App_CL、DCR dcr-da を作る |
| 2 | `bash send.sh` | App_CL に 10 件送る |
| 3 | `bash assign-reader.sh` | 読ませるユーザーに、ワークスペースの閲覧者（Reader）を割り当てる |
| 4 | ポータル：読ませるユーザーで「ログ」 | 既定のモードでは閲覧者でも 10 件読めることを確かめる |
| 5 | ポータル：「プロパティ」⇒「データ認可モード」 | 「データ アクションのみ」を選ぶ（選んだ時点で保存される） |
| 6 | ポータル：読ませるユーザーで「ログ」 | 閲覧者では 0 件になることを確かめる（記事では約 4 分。所有者も 0 件になる） |
| 7 | `bash assign-ladr.sh` | 読ませるユーザーに Log Analytics Data Reader を足し、また読めることを確かめる |

- `send.sh` は Logs Ingestion API でテスト データを送ります。自分への Monitoring Metrics Publisher の割り当てが効くまで 403 になることがあるので、数分おいて送り直してください。新しいテーブルへの初回の取り込みは 10 分ほどかかります。
- `q.sh "<KQL>"` は、実行した人（管理者）の権限で Query API を呼びます。読ませるユーザーの見え方は、そのユーザーでポータルの「ログ」を開いて `queries.kql` のクエリを実行して確かめます。
- ロールの割り当てや設定を変えてから結果が変わるまで、10〜15 分ほどかかることがあります。

## 片付け

```bash
az group delete -n rg-da-demo --yes
```
