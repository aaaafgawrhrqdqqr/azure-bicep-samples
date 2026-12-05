# monitor-grafana-dashboards

- 記事：https://taiyakiman1125.com/archives/__ID__

ブログ「たいやきまんの技術備忘録」の記事「Azure Monitor の Grafana ダッシュボードとは」で使ったスクリプトです。

Azure ポータルの「モニター」⇒「Grafana を使用したダッシュボード」（追加コストなし）で、ストレージのメトリックと Log Analytics のログのパネルを作り、保存したダッシュボード（`Microsoft.Dashboard/dashboards`）を Bicep でも作ります。Azure Managed Grafana のワークスペースは作りません。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash
- ロールの割り当てができること（自分に Storage Blob Data Contributor を付けるため）
- 既定のリソース グループ `rg-amd-demo`、リージョン `japaneast`（`env.sh` で変えられる）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | リソース グループ（`expires` タグつき）、Log Analytics ワークスペース、ストレージ（Blob のログを診断設定でワークスペースへ）を作り、自分に Storage Blob Data Contributor を付ける |
| ② | `./traffic.sh` | Blob の書き込み・一覧・読み取りを 20 回（`N` で変更）と、存在しない Blob の読み取り（404）を 1 回行う |
| ③ | ポータル | 「モニター」⇒「Grafana を使用したダッシュボード」⇒「新規」⇒「新しいダッシュボード」。Metrics（blobservices の Transactions、API name で分割）と Logs（`queries.kql`、視覚化は Table）のパネルを作り、英数字とダッシュの名前で `rg-amd-demo` に保存する |
| ④ | `az deployment group create -g rg-amd-demo -f dashboard.bicep -p storageAccountName=<ストレージ名>` | 同じメトリックのパネルを持つダッシュボード `storage-demo-code` を Bicep で作る |
| ⑤ | `./cleanup.sh` | リソース グループを消す（保存したダッシュボードも消える） |

## 実行した結果（2026-12-06、東日本）

- ギャラリーの組み込み（Azure-managed）のダッシュボードは 8 グループ・94 個。「Azure | Insights | Storage Accounts」は開くだけでリソースが選ばれ、メトリックが出た
- 新しいパネルで選べるデータ ソースは Azure Monitor、Azure Data Explorer、TestData。Azure Monitor のサービスは Metrics・Logs・Traces・Azure Resource Graph
- 「名前を付けて保存」で既定のタイトル（日本語のポータルでは `ダッシュボード-12-06-2026-03-54` の形）のままだと、リソース名として無効というエラーになった。英数字とダッシュの名前（2〜30 文字）にすると保存できた
- 保存したダッシュボードは `Microsoft.Dashboard/dashboards`（タグ `GrafanaDashboardResourceType: Azure Monitor` が自動で付く）
- 「ARM テンプレートとしてエクスポート」の API バージョンは `2025-09-01-preview`。`dashboards` と `dashboards/dashboardDefinitions`（`serializedData` にパネルの JSON）の 2 つ
- Bicep のパネルで target に `subscription` がないと、400 `InvalidSubscriptionId` になった
- 費用：ストレージと Log Analytics の取り込みだけ（1 円未満）。Grafana の部分に課金のメーターはない（Retail Prices API で確認）
