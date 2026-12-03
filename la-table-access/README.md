# la-table-access

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics でテーブルごとに読める人を分ける」で使ったスクリプトと KQL です。

- 記事：https://taiyakiman1125.com/archives/6879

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
| 1 | `bash create.sh` | rg-ta-demo、law-ta、テーブル AppA_CL と AppB_CL、DCR dcr-ta（変換で A と B に振り分け）を作る |
| 2 | `bash send.sh` | A で始まる 10 件と B で始まる 10 件を送る |
| 3 | `bash assign.sh` | 読ませるユーザーに、AppA_CL だけを読める条件付きの Log Analytics Data Reader を割り当てる |
| 4 | ポータル：読ませるユーザーで「ログ」を開く | `queries.kql` のクエリで、AppA_CL だけが読めることを確かめる |

- `send.sh` は Logs Ingestion API でテスト データを送ります。自分への Monitoring Metrics Publisher の割り当てが効くまで 403 になることがあるので、数分おいて送り直してください。新しいテーブルへの初回の取り込みは 10 分ほどかかります。
- `q.sh "<KQL>"` は、実行した人（管理者）の権限で Query API を呼びます。読ませるユーザーの見え方は、そのユーザーでポータルの「ログ」を開いて `queries.kql` のクエリを実行して確かめます。
- ロールの割り当てや設定を変えてから結果が変わるまで、10〜15 分ほどかかることがあります。

## 片付け

```bash
az group delete -n rg-ta-demo --yes
```
