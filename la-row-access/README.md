# la-row-access

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics で行ごとに読める範囲を分ける」で使ったスクリプトと KQL です。

- 記事：https://taiyakiman1125.com/archives/6900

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
| 1 | `bash create.sh` | rg-rl-demo、law-rl、テーブル AppLog_CL（Team 列あり）、DCR dcr-rl を作る |
| 2 | `bash loop.sh` | `send.sh` を 204 になるまで繰り返し、Team が A と B の行を 10 件ずつ送る |
| 3 | `bash assign.sh` | 読ませるユーザーに、「AppLog_CL の Team が A」の行だけを読める条件付きの Log Analytics Data Reader を割り当てる |
| 4 | ポータル：読ませるユーザーで「ログ」を開く | `queries.kql` のクエリで、A の行だけが返ることを確かめる |

- `send.sh` は Logs Ingestion API でテスト データを送ります。自分への Monitoring Metrics Publisher の割り当てが効くまで 403 になることがあるので、数分おいて送り直してください。新しいテーブルへの初回の取り込みは 10 分ほどかかります。
- `q.sh "<KQL>"` は、実行した人（管理者）の権限で Query API を呼びます。読ませるユーザーの見え方は、そのユーザーでポータルの「ログ」を開いて `queries.kql` のクエリを実行して確かめます。
- ロールの割り当てや設定を変えてから結果が変わるまで、10〜15 分ほどかかることがあります。
- LAQueryLogs で条件が効いたクエリを見るには、ワークスペースの診断設定で Audit を同じワークスペースに送る設定が要ります（記録が出始めるまで時間がかかることがあります）。

## 片付け

```bash
az group delete -n rg-rl-demo --yes
```
