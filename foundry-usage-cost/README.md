# foundry-usage-cost

ブログ「たいやきまんの技術備忘録」の記事「Foundry の利用量とコストをデプロイ別に可視化する」で使ったスクリプトと KQL です。

https://taiyakiman1125.com/archives/6682

## 前提

- Azure CLI（`az login` 済み）
- bash、curl
- Python 3（スクリプトは `python` コマンドで呼ぶ）
- スクリプトはこのフォルダーで実行する（extract.sh が to-rows.py を、workbook.sh が make-workbook.py を呼ぶ）

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | create.sh | RG、Foundry（fdy-mc-<日時>）、gpt-5-mini のデプロイ team-a（容量 20）と team-b（容量 1）、Log Analytics（law-mc）を作る |
| 2 | diag.sh | Foundry の診断設定で AllMetrics とログを law-mc に送る（記事の①。記事ではポータルの画面で説明） |
| 3 | traffic.sh | 20 秒おきに team-a に 3 回、team-b に 2 回ずつ要求を送る（既定 30 回） |
| 4 | ポータル：Foundry ⇒ メトリック | ModelDeploymentName で分割すると team-a と team-b に分かれる。AzureMetrics では合計 1 行だけになる |
| 5 | ingest-setup.sh | カスタム テーブル FoundryUsage_CL、直接インジェスト用の DCR（dcr-foundry-usage）を作り、サインイン中のユーザーに DCR の「監視メトリック発行者」ロールを割り当てる |
| 6 | extract.sh | Metrics REST API で直近 3 時間分をデプロイ別に取り出し、Logs Ingestion API で FoundryUsage_CL に送る。新しいテーブルに行が見えるまで記事では約 7 分 |
| 7 | q.sh | 引数の KQL を law-mc で実行する（queries.kql を 1 行にして渡す） |
| 8 | workbook.sh | make-workbook.py でワークブックの定義を作り、rg-mc-demo にワークブックを作る |
| 9 | ポータル：ワークブックを開く | 期間と単価のパラメーターで、デプロイ別の概算コストと 429 の割合を見る |

Foundry の名前は create.sh が末尾に日時を付けて作ります。diag.sh、extract.sh、traffic.sh では、元は記事の検証時の名前を直書きしていたところを、`az cognitiveservices account list` で rg-mc-demo の `fdy-mc-` で始まる名前を取る形に直しています。extract.sh のログ インジェストのエンドポイントも、DCR から取る形に直しています。

## 片付け

```bash
az group delete -n rg-mc-demo --yes
```

## 費用

記事の検証でのトークンの概算コストは team-a 7.6 円、team-b 1.18 円（トークン × 定価の概算）。
