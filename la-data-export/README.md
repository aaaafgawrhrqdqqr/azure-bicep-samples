# la-data-export

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics のデータ エクスポートでログをストレージに送る」で使ったスクリプトです。
https://taiyakiman1125.com/archives/6847

## 前提

- Azure CLI（`az login` 済み）
- bash（Windows では Git Bash。`export MSYS_NO_PATHCONV=1` はそのためのもの）
- `python` コマンドで動く Python 3、curl

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `export SA=<ストレージ アカウント名>` のあと `bash create.sh` | RG `rg-le-demo`、ワークスペース `law-le`、Analytics のカスタム テーブル `AppExp_CL`、DCR `dcr-le`、ストレージ アカウント（StorageV2、LRS）を作り、サインイン中のユーザーに DCR の「Monitoring Metrics Publisher」を割り当てる |
| 2 | ポータル：「ルール」⇒「データ エクスポート ルール」⇒「作成」 | ルール名 `export-to-storage`、テーブル `AppExp_CL`、宛先に手順 1 のストレージ アカウントを選ぶ |
| 3 | `bash watch.sh` | 2 分おきに 100 件を送り（`send.sh`）、ストレージのコンテナーと BLOB の数を `watch.log` に記録する（60 分） |
| 4 | `az storage blob list ...`（記事の ③ のコマンド） | コンテナー `am-appexp-cl` のファイル名、サイズ、作成・更新時刻を見る |

- 記事では、ルールの作成から約 4 分後に送ったデータから届いた。それより前に送ったデータはエクスポートされなかった（公式は開始まで約 30 分）。
- `send.sh` は引数の回の番号ごとに 100 件ずつ送る（例：`bash send.sh 1 2 3`）。`q.sh` はワークスペースにクエリを実行する補助スクリプト。
- 元のスクリプトから次の 3 か所を直した。
  - `create.sh`：検証時のストレージ アカウント名を直書きしていたので、環境変数 `SA` で渡す形にした（名前は全体で一意にする）。
  - `watch.sh`：同じ名前を、`az storage account list -g rg-le-demo` で取得する形にした。
  - `send.sh`：Logs Ingestion のエンドポイントを直書きしていたので、DCR から `az rest --query properties.endpoints.logsIngestion` で取得する形にした。

## 片付け

```bash
az group delete -n rg-le-demo --yes
```

## 費用

エクスポートした JSON のバイト数で課金される（東日本は 23.0688 円/GB、2026 年 12 月）。1 行は Log Analytics の課金サイズの約 4.5 倍だった。
