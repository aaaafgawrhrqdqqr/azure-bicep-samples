# la-summary-rules

ブログ「たいやきまんの技術備忘録」の記事「集計ルールで Basic のログを集計して Analytics に残す」で使ったスクリプトと KQL です。

https://taiyakiman1125.com/archives/6741

## 前提

- Azure CLI（`az login` 済み）
- bash、curl
- Python 3（send.sh の中で `python` コマンドとして呼ぶ）

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | RG `rg-sr-demo`、ワークスペース `law-sr`、Basic の AppBasic_CL、DCR `dcr-sr` を作り、自分に「Monitoring Metrics Publisher」を割り当て、ワークスペースの診断設定で SummaryLogs を有効にする |
| 2 | ポータル：「Log Analytics」⇒「ルール」⇒「要約ルール」⇒「作成」 | ルール名 `sr-level-count`、宛先は新しいカスタム ログ テーブル `AppSummary_CL`（`_CL` は自動で付く）、クエリは queries.kql の 1 つ目、実行間隔 20 分、遅延は既定（空欄） |
| 3 | `bash send.sh [回数]` | 2 分おきに 50 件ずつ AppBasic_CL に送る（回数の既定は 23） |
| 4 | AppSummary_CL を見る | 記事では 14:00〜14:20 のビンの結果が 14:26 に入った（ビンの終わりから約 6 分） |
| 5 | `commands.sh` のコマンド | 元の AppBasic_CL を同じ時間帯で数え、件数が合うか確かめる |
| 6 | queries.kql の LASummaryLogs のクエリ | 実行の記録を見る。ルールの一覧の「最終実行時刻」は「—」のままだったので、こちらで確かめる |

q.sh / qs.sh は、引数の KQL を `law-sr` に対して /query・/search（timespan=P1D）で実行する補助スクリプトです。AppSummary_CL は Analytics なので q.sh（/query）で読めます。

commands.sh は記事のコード画像のコマンドです。`$WS` にはワークスペースの customerId（qs.sh の 1 行目と同じ方法で取得）を入れ、`datetime(...)` の日時は自分のビンの時刻（UTC）に置き換えてください。

元のスクリプトでは send.sh に、実行時に作られた DCR のログ取り込みエンドポイントを直書きしていました。公開版では `az rest --method get` で DCR の `properties.endpoints.logsIngestion` を取得する形に直しています。

## 費用

集計ルール自体は無料です。元が Basic のテーブルなので、実行のたびのスキャンのクエリ料金と、結果の取り込み料金がかかります。

## 片付け

```bash
az group delete -n rg-sr-demo --yes
```
