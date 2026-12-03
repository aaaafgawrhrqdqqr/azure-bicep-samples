# la-search-jobs

ブログ「たいやきまんの技術備忘録」の記事「検索ジョブで Basic のログから必要な行を取り出す」で使ったスクリプトと KQL です。

https://taiyakiman1125.com/archives/6813

## 前提

- Azure CLI（`az login` 済み）
- bash、curl
- Python 3（gen.py の実行）

## 手順

gen.py と upload.sh は同じフォルダーで実行します（upload.sh は gen.py が作る rows0〜4.json を読みます）。

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | RG `rg-sj-demo`、ワークスペース `law-sj`、Basic の AppBasic_CL、DCR `dcr-sj` を作り、自分に「Monitoring Metrics Publisher」を割り当てる |
| 2 | `python gen.py` | テスト用のログ 1,000 件（Error の行の Message は「payment failed order 番号」）を 200 件ずつ rows0〜4.json に作る |
| 3 | `bash upload.sh` | Logs Ingestion API で AppBasic_CL に送る |
| 4 | ポータル：「Log Analytics」⇒「ログ」 | KQL モードで queries.kql のクエリを書き、「実行」の右の矢印 ⇒「検索ジョブとして実行」。新しいテーブル名は `PaymentErrors`（末尾に `_SRCH` が付く） |
| 5 | 結果の PaymentErrors_SRCH を見る | 記事では状態が約 3 分半で Succeeded になり、行が見えたのはその約 4 分後（実行から約 7 分半） |

q.sh / qs.sh は、引数の KQL を `law-sj` に対して /query・/search（timespan=P1D）で実行する補助スクリプトです。PaymentErrors_SRCH は Analytics なので q.sh（/query）で読めます。

元のスクリプトでは upload.sh に、実行時に作られた DCR のログ取り込みエンドポイントを直書きしていました。公開版では `az rest --method get` で DCR の `properties.endpoints.logsIngestion` を取得する形に直しています。

## 費用

検索ジョブは、Basic のテーブルでは検索した期間の全量のスキャンが課金され、結果は Analytics の取り込みとして課金されます。

## 片付け

```bash
az group delete -n rg-sj-demo --yes
```
