# log-table-plans

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics のテーブル プラン比較｜分析・Basic・補助」で使ったスクリプトと KQL です。

- 記事：https://taiyakiman1125.com/archives/7361

## 前提

- Azure CLI（`az login` 済み、リソースを作れる権限）
- bash と python3（Windows は Git Bash で確認しました）
- curl

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| 1 | `bash create.sh` | リソース グループ rg-tp-demo、ワークスペース law-tp、クエリ監査（診断設定 Audit を自分自身へ）、分析・Basic・補助のカスタム テーブル、Direct の DCR dcr-tp を作り、自分に Monitoring Metrics Publisher を付ける |
| 2 | `bash send.sh run1 us` | 同じ 100 件を 3 つのテーブルへ送る（引数は Message 列に入る印と、TimeGenerated の形：us＝小数 6 桁、s＝秒まで） |
| 3 | `bash poll.sh run1` | 3 つのテーブルにデータが見えるまで 10 秒ごとに数える（Search API を使う） |
| 4 | `bash q.sh query "<KQL>"` / `bash q.sh search "<KQL>"` | Query API と Search API でクエリする。Basic は Query API でエラー、補助は Query API で 0 件になった |
| 5 | `bash alerts.sh` | 3 つのテーブルに、ログ検索アラートと単純なログ検索アラートを作ってみる（Basic のログ検索アラートと補助の単純なログ検索アラートは作成時にエラー） |
| 6 | `bash send.sh run2 us` のあと `bash alertcheck.sh` | 数分おいて、発生したアラートを一覧にする |
| 7 | `bash switch.sh TpBasic_CL Analytics` | プランを切り替える（作るときの指定が 1 回目の変更に数えられ、1 週間は止められた） |
| 8 | `queries.kql` | ポータルのログで、件数と課金対象サイズ、取り込みまでの時間、クエリ監査を見る |

- 補助のテーブルは、テーブルの REST API の api-version 2025-02-01 では `Table plan 'Auxiliary' is not supported` になりました。スクリプトは 2025-07-01 を使います。
- 自分へのロールの割り当てが効くまで、`send.sh` は 403 になることがあります。
- アラート ルール（5 分ごと）は月額の料金がかかるので、試したらすぐ消してください。

## 片付け

```bash
az group delete -n rg-tp-demo --yes
```

アラート ルールと DCR へのロールの割り当ても、リソース グループと一緒に消えます。
