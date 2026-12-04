# Application Insights のサンプリングと取り込み量

- 記事：https://taiyakiman1125.com/archives/7097

手元の PC から OpenTelemetry（Microsoft OpenTelemetry Distro for Python）で同じ 1,000 件の要求を送り、
サンプリングの種類ごとに、取り込まれた行数・itemCount で推定した件数・課金サイズを比べるスクリプトです。

## 前提

- Azure CLI（`az login` 済み）。拡張機能は使わず、Application Insights とクエリは `az rest` で呼びます
- Git Bash などの bash（Windows では `export MSYS_NO_PATHCONV=1` をスクリプト内で設定済み）
- Python 3.10 以降と、仮想環境に `pip install microsoft-opentelemetry`
- 接続文字列は `send.sh` が実行時に取得して環境変数で渡します（ファイルには保存しません）

## 手順

| 順 | 実行するもの | 内容 |
| --- | --- | --- |
| 1 | `bash create.sh` | リソース グループ `rg-sp-demo`、Log Analytics ワークスペース、ワークスペース ベースの Application Insights を作る |
| 2 | `python -m venv .venv` → `.venv/Scripts/pip install microsoft-opentelemetry` | 送信用の仮想環境を作る（以降 `PY=.venv/Scripts/python.exe` を付けて実行） |
| 3 | `bash send.sh sp-none microsoft.fixed_percentage 1.0` | サンプリングなし（100%）で 1,000 件送る |
| 4 | `bash send.sh sp-fixed microsoft.fixed_percentage 0.1` | 固定レート 10% で送る |
| 5 | `bash send.sh sp-default` | 既定（レート制限 5 トレース/秒）で送る |
| 6 | `bash ingestion-sampling.sh 10` → `bash send.sh sp-ingest1 microsoft.fixed_percentage 1.0` | 取り込み時サンプリング 10% で送る |
| 7 | `bash send.sh sp-both microsoft.fixed_percentage 0.1` | 取り込み時 10% のまま、アプリ側も 10% で送る |
| 8 | `bash check.sh` | ロール名ごとに行数・推定件数・エラー・課金サイズを比べる（数分待ってから） |
| 9 | `bash check.sh usage` | Usage テーブルで課金対象の量を見る（反映まで 1 時間ほどかかることがある） |
| 10 | `bash ingestion-sampling.sh 100` | 取り込み時サンプリングを元に戻す |

`send.sh` は 1 秒に 50 件のペースで 20 秒送り、50 件に 1 件を 500 エラーにします。
件数とペースは `COUNT` と `RATE` の環境変数で変えられます。

KQL は `queries.kql` にあります（③は Application Insights の「ログ」、ほかは Log Analytics ワークスペースの「ログ」で実行）。

## 費用

- 取り込みは 1 回あたり 1 MB 未満です。Log Analytics の分析ログの取り込みは、価格 API（西日本）で最初の 5 GB が 0 円、超えた分が 1 GB あたり約 568 円です
- Application Insights とワークスペースには、時間で増える料金はありません

## 片付け

```bash
bash cleanup.sh
```

リソース グループごと削除します。
