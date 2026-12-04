# Azure Monitor の正常性モデルで、App Service の 404 から状態を変える

- 記事：https://taiyakiman1125.com/archives/7180

無料の App Service（Linux、F1）に Azure Monitor の正常性モデルを付け、存在しないパスへの要求（404）の数を変えて、
エンティティの状態が「正常 → 低下 → 異常 → 正常」と変わるまでの時間を測るスクリプトです。

## 前提

- Azure CLI 2.75.0 以降（`az login` 済み）と Bicep（`az bicep install`）。`health-models` の拡張機能は使わず、状態と履歴は `az rest` で読みます
- Git Bash などの bash（Windows では `export MSYS_NO_PATHCONV=1` をスクリプト内で設定済み）
- サブスクリプションの「共同作成者」と、ロールを割り当てられる権限（「ロールベースのアクセス制御の管理者」または「所有者」）
- 正常性モデルを作れるリージョン（日本では西日本 `japanwest` だけ。`az provider show -n Microsoft.CloudHealth` の `healthmodels` の locations で確認）

## 手順

| 順 | 実行するもの | 内容 |
| --- | --- | --- |
| 1 | `bash create.sh` | `Microsoft.CloudHealth` の登録、リソース グループ `rg-hm-demo`、App Service（F1）と静的ページ、`main.bicep`（正常性モデル、ID の「閲覧者」、認証設定、エンティティとシグナル、関係）を作る。名前は `hm.env` に保存 |
| 2 | `bash watch.sh > watch.log &` | 20 秒ごとに、ルートと WebApp の状態、シグナルの値を記録する |
| 3 | `bash load.sh 0 4` | 404 なしで 4 分送る（正常のまま） |
| 4 | `bash load.sh 2 6` | 1 分に 404 を 2 件、6 分送る（低下のしきい値 0 を超える） |
| 5 | `bash load.sh 12 6` | 1 分に 404 を 12 件、6 分送る（異常のしきい値 5 を超える） |
| 6 | （送るのを止めて 10 分ほど待つ） | 正常に戻るまでの時間を見る |
| 7 | `bash check.sh` | 状態の移り変わり（getHistory）、シグナルの値の履歴（getSignalHistory）、App Service のメトリックを表示する |

シグナルは `main.bicep` の `http-4xx` です（Http4xx の 1 分の合計、更新間隔 1 分、低下は 0 より大きい、異常は 5 より大きい）。

## 費用

- App Service の F1 は無料です
- 正常性モデルは、有効なシグナルの数と種類で課金されます。価格 API（西日本）でメトリック シグナルは 1 つ月 47.7285 円で、評価した期間の分だけかかります（数時間なら数円）

## 片付け

```bash
bash cleanup.sh
```

リソース グループごと削除します（App Service、正常性モデル、ロールの割り当て）。`Microsoft.CloudHealth` の登録は残ります。
