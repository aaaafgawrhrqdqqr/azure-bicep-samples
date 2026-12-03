# dcr-metric-export

ブログ「たいやきまんの技術備忘録」の記事「メトリックを DCR でディメンション付きで LAW に送る」で使ったスクリプトと KQL です。

https://taiyakiman1125.com/archives/6704

## 前提

- Azure CLI（`az login` 済み）
- bash

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | create.sh | RG、ストレージ 2 つ（stmx1<日時>、stmx2<日時>）、Log Analytics（law-mx）を作り、stmx1 の Blob サービスに診断設定（カテゴリ Transaction）を付ける |
| 2 | ポータル：モニター ⇒ データ収集ルール ⇒ 作成 | 名前 dcr-mx-metrics、rg-mx-demo、Japan East、テレメトリの種類 Platform telemetry。リソースは 2 つのストレージの blob、メトリックは Transactions と Ingress、宛先は law-mx |
| 3 | traffic.sh | 両方の Blob に 30 秒おきにアップロード、一覧、存在しない Blob の取得を送る（既定 15 回。stmx1 は 4 回ずつ、stmx2 は 1 回ずつ） |
| 4 | q.sh | 引数の KQL を law-mx で実行する（queries.kql を 1 行にして渡す） |

- 記事では、データが入り始めるまで診断設定は約 15 分、DCR は約 12 分。DCR は作成直後の数分間の分が入らなかった。
- traffic.sh では、元は記事の検証時のストレージ名を直書きしていたところを、`az storage account list` で rg-mx-demo の `stmx1`／`stmx2` で始まる名前を取る形に直しています。

## 片付け

```bash
az group delete -n rg-mx-demo --yes
```

記事では、関連付けたリソースを先に消すと DCR の削除が ExistingAssociationsPreventDelete で止まり、DCR の削除 API で deleteAssociations パラメーターを true にすると消せました。
