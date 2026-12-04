# powerbi-azure-report

- 記事：https://taiyakiman1125.com/archives/7235

Microsoft 365 E5 などに含まれる Power BI Pro で、Azure のコスト（Cost Management のエクスポート）と監視のデータ（Log Analytics のクエリ結果）をレポートにするための準備スクリプトです。Power BI 側は Power BI サービス（Web）だけで操作します（Power BI Desktop は使いません）。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash。`az costmanagement` などの拡張は使わず、`az rest` で REST API を呼びます
- 権限：サブスクリプションの共同作成者以上（コストのエクスポートの作成）、ストレージのロール割り当て（ユーザー アクセス管理者または所有者）
- Power BI Pro（Microsoft 365 E5 に含まれる）または PPU のライセンス

## 手順

| 順番 | スクリプト／操作 | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-pb-demo`（東日本）に ADLS Gen2 のストレージ（階層型名前空間あり）、コンテナー `costexports`、Log Analytics ワークスペース `law-pb` を作る。Blob の読み書きログを `law-pb` に送り、サインインした人に Storage Blob Data Reader を付ける |
| ② | `./export.sh` | サブスクリプションのコスト（実績、月初からの累計）を毎日 CSV で出すエクスポート `pb-daily-actual` を作り、すぐ 1 回実行する。初めてなら先に `az provider register -n Microsoft.CostManagementExports --wait`（未登録だと `RP Not Registered` の 400） |
| ③ | `./check.sh` | エクスポートの実行履歴と、出たファイル（CSV と manifest.json）を確かめる。実行から最大 4 時間ほどかかる |
| ④ | Power BI（Web） | 「新しい項目」⇒「セマンティック モデル」⇒「データの取得」⇒ Azure Data Lake Storage Gen2（または「空のクエリ」に `pq/cost-from-adls.pq`）。認証は組織アカウント |
| ⑤ | Log Analytics | `queries.kql` の ① を実行し、「エクスポート」⇒「Power BI (新しいデータセット)」でセマンティック モデルを作る |
| ⑥ | Power BI（Web） | 2 つのセマンティック モデルで「スケジュールされた更新」と「データ ソースの資格情報」を設定する |

`RG`・`LOC`・`LAW`・`STG`・`EXPORT` は環境変数で変えられます。

- Cost Management コネクタ（Power BI Desktop 専用）は EA と MCA（直接）だけが対象で、今は更新されていません。公式はエクスポート＋ADLS Gen2 コネクタを推奨しています
- ADLS Gen2 コネクタは RBAC が必要（ACL だけでは読めない）、URL はコンテナーまで（サブフォルダーは指定できない）
- Log Analytics の「Power BI (新しいデータセット)」はワークスペースへの `Microsoft.OperationalInsights/workspaces/write`（Log Analytics 共同作成者など）が必要です
- エクスポートの `dataVersion` は 2021-10-01（2023-05-01 は `not supported` の 400 になった）。CSV の `date` は MM/DD/YYYY なので、Power BI ではロケール en-US で日付に変える
- 「Power BI (M クエリとして)」で出る M は Power BI Desktop と Excel 用です（`pq/README-mquery.md`）

## 費用

- ストレージ：Hot LRS 1 GB・月あたり約 3.2 円（エクスポートの CSV は小さい）
- Log Analytics：分析ログの取り込み 1 GB あたり約 531 円。Blob のログは数 KB〜数 MB
- コストのエクスポートと Power BI Pro（ライセンスに含まれる）に追加の費用なし

## 片付け

```bash
./cleanup.sh   # エクスポートと rg-pb-demo を消す
```

Power BI のセマンティック モデルとレポートは、Power BI のワークスペースで削除してください。
