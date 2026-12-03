# la-query-audit

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics のクエリ監査で誰が何を実行したかを記録する」で使ったスクリプトと KQL です。
https://taiyakiman1125.com/archives/6862

## 前提

- Azure CLI（`az login` 済み）
- bash

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | RG `rg-qa-demo` とワークスペース `law-qa` を作る |
| 2 | ポータル：「監視」⇒「診断設定」⇒「診断設定を追加する」 | 名前 `query-audit`、カテゴリ Audit を選び、Log Analytics ワークスペース `law-qa` に送る |
| 3 | `bash q.sh "<KQL>"` を 3 回 | `queries.kql` の 3 つのクエリを API から実行する |
| 4 | ポータル：「ログ」 | クエリを 1 回実行する |
| 5 | ポータル：「ログ」で `LAQueryLogs` を見る | RequestClientApp、AADClientId、ResponseCode、QueryText を確かめる |

- 手順 2 では、既定でサブスクリプション内の別のワークスペースが選ばれていることがある。保存の前に `law-qa` になっているか確かめる。
- 記録は実行から 2〜5 分後に届いた。
- `qs.sh` は、`/search` のエンドポイント（期間 1 日）にクエリを送る補助スクリプト。記事の手順では使っていない。

## 片付け

```bash
az group delete -n rg-qa-demo --yes
```

## 費用

クエリ監査そのものは無料で、送ったデータの取り込みには料金がかかる。
