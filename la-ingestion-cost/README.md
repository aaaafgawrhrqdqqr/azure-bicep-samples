# la-ingestion-cost

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics の取り込みコストを変換と Basic で下げる」で使ったスクリプトと KQL です。

https://taiyakiman1125.com/archives/6724

## 前提

- Azure CLI（`az login` 済み）
- bash、curl
- Python 3（gen.py の実行）

## 手順

すべて同じフォルダーで実行します（upload.sh は gen.py が作る rows0〜4.json を読みます）。

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | RG `rg-lc-demo`、ワークスペース `law-lc`、カスタム テーブル 3 つ（AppRaw_CL・AppSlim_CL は Analytics、AppBasic_CL は Basic）を作る |
| 2 | ポータル：「Log Analytics」⇒「テーブル」 | AppBasic_CL のプランが「基本」になっていることを見る。プランの変更は 1 つのテーブルにつき 1 週間に 1 回まで |
| 3 | `bash dcr.sh` | DCR `dcr-lc`（データ フロー 3 つ、AppSlim_CL だけ変換あり）を作り、自分に「Monitoring Metrics Publisher」を割り当てる |
| 4 | `python gen.py` | テスト用のログ 1,000 件を 200 件ずつ rows0〜4.json に作る |
| 5 | `bash upload.sh` | Logs Ingestion API で送る。応答は 204。記事では約 7 分後にテーブルに入った |
| 6 | ポータル：「ログ」 | queries.kql の union のクエリで、テーブルごとの行数と _BilledSize を比べる |
| 7 | `bash qs.sh "<KQL>"` | Basic の AppBasic_CL を /search で読む（KQL は queries.kql）。`q.sh`（/query）で AppBasic_CL を読むとエラーになる |

q.sh / qs.sh は、引数の KQL を `law-lc` に対して /query・/search（timespan=P1D）で実行する補助スクリプトです。

元のスクリプトでは upload.sh に、実行時に作られた DCR のログ取り込みエンドポイントを直書きしていました。公開版では `az rest --method get` で DCR の `properties.endpoints.logsIngestion` を取得する形に直しています。

## 費用

取り込みは課金対象サイズ（GB）にテーブル プランの単価をかけた額です。Basic のテーブルへのクエリには、スキャン量に応じた料金がかかります。

## 片付け

```bash
az group delete -n rg-lc-demo --yes
```
