# managed-grafana

- 記事：https://taiyakiman1125.com/archives/7328

ブログ「たいやきまんの技術備忘録」の記事「Azure Managed Grafana とは｜Azure Monitor のダッシュボードを作る」で使ったスクリプトです。

Azure Managed Grafana（Standard X1）を作り、ワークスペースのシステム割り当てマネージド ID に「監視閲覧者」をリソース グループだけに付けて、Azure Monitor のメトリックと Log Analytics のログのパネルを 1 枚のダッシュボードに並べます。

## 前提

- Azure CLI（`az login` 済み。`az grafana` を初めて実行すると amg 拡張機能が入る）、Git Bash などの bash、Python 3（JSON の書き換えだけ）
- ロールの割り当てができること（所有者、またはユーザー アクセス管理者）
- 既定のリソース グループ `rg-gf-demo`、リージョン `japaneast`（`env.sh` で変えられる）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | Log Analytics ワークスペース、ストレージ（Blob のログを診断設定でワークスペースへ）、Azure Managed Grafana（Standard）を作る。`--skip-role-assignments` で既定の割り当て（サブスクリプション全体の監視閲覧者）を止め、Grafana の ID に監視閲覧者（リソース グループ）、自分に Grafana 管理者（ワークスペース）と Storage Blob Data Contributor（ストレージ）を付ける |
| ② | `./traffic.sh` | Blob の書き込み・一覧・読み取りを 20 回（`N` で変更）と、存在しない Blob の読み取り（404）を 1 回行う |
| ③ | `./dashboard.sh` | データ ソース「Azure Monitor」（マネージド ID）に既定のサブスクリプションを入れ、`dashboard.template.json` から、メトリック 2 つとログ 2 つのパネルを持つダッシュボードを読み込む |
| ④ | ブラウザー | エンドポイント（`az grafana show --query properties.endpoint`）を開き、Dashboards の「Storage demo (metrics + logs)」と、Azure Monitor フォルダーの組み込みダッシュボード「Azure / Insights / Storage Accounts」を見る |
| ⑤ | `./cleanup.sh` | リソース グループを消す（Grafana のノードは時間課金なので、確かめたらすぐ消す） |

## 実行した結果（2026-12-05、東日本）

- `--sku-tier Essential` は CLI で「not supported」、ARM の PUT でも `SkuIsNotSupported` になり、作れなかった
- Standard・X1・Grafana 12.4.13。組み込みダッシュボードは 4 フォルダーに 47 個
- 監視閲覧者をリソース グループだけに付けると、組み込みダッシュボードのリソース グループの一覧には `rg-gf-demo` しか出なかった
- データ ソースの既定のサブスクリプションが空のまま Save & test すると、Log Analytics の確認だけ `InsufficientAccessError` で失敗した。既定のサブスクリプションを入れると成功した（空のままでも、ワークスペースを指定したログのパネルは表示できた）
- `StorageBlobLogs` の `StatusCode` は文字列なので、比べるときは `toint(StatusCode)` にする
- 料金（Retail Prices API、東日本）：Standard Node 1 時間 7.8895 円、アクティブ ユーザー 1 人 月 954.57 円（日割り）
