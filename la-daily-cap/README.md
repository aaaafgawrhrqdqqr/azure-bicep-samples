# la-daily-cap

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics の日次上限を超えたときの動きとアラート」で使ったスクリプトと KQL です。
https://taiyakiman1125.com/archives/6829

## 前提

- Azure CLI（`az login` 済み）
- bash（Windows では Git Bash。`export MSYS_NO_PATHCONV=1` はそのためのもの）
- `python` コマンドで動く Python 3、curl

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | RG `rg-dc-demo`、ワークスペース `law-dc`、Analytics のカスタム テーブル `AppCap_CL`、DCR `dcr-dc` を作り、サインイン中のユーザーに DCR の「Monitoring Metrics Publisher」を割り当てる |
| 2 | ポータル：「使用量と推定コスト」⇒「日次上限」 | 日次上限をオンにし、0.023 GB/日にする |
| 3 | ポータル：「監視」⇒「警告」⇒「推奨されるアラートの設定」 | 「Data ingestion has reached the daily cap configured in the workspace」のルールを作る |
| 4 | `bash send.sh` | `gen.py` で作った約 0.8 MB を 20 秒おきに 50 回送る |
| 5 | `bash send2.sh` | 上限に達したあと、100 件（約 0.2 MB）を 60 秒おきに送り続ける（回の番号は 51〜130） |
| 6 | 記事の ④ のコマンド（`az rest` で scheduledQueryRules を作成） | `queries.kql` の 2 つ目のクエリでログ検索アラート `daily-cap-overquota` を作る |

- 記事では、上限を超えてから約 41 分後（合計 47.2 MB）に取り込みが止まった。止まったあとも送信の API は 204 を返す。
- 手順 6 のルールは、作成から約 3 分後に発火した。
- `q.sh` はワークスペースにクエリを実行する補助スクリプト（例：`bash q.sh "<KQL>"`）。
- `send.sh` と `send2.sh` の Logs Ingestion のエンドポイントは、元は検証時の値を直書きしていたが、DCR から `az rest --query properties.endpoints.logsIngestion` で取得する形に直した。

## 片付け

```bash
az group delete -n rg-dc-demo --yes
```

手順 3 でポータルから作った推奨アラート ルールは、作成先のリソース グループを確認し、`rg-dc-demo` の外にあれば別に削除する。

## 費用

日次上限はちょうど上限で止まらず、超えた分も収集され課金される（記事では上限の約 2 倍まで取り込まれた）。推奨アラート ルールの推定の月額は 1.50 USD と表示された。
