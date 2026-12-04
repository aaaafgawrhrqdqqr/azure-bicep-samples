# exposure-management

- 記事：https://taiyakiman1125.com/archives/7197

Microsoft Security Exposure Management（セキュリティ露出管理）に、どんなデータが入っているかを読み取りだけで確かめるスクリプトと KQL です。
設定は何も変えません。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3
- Resource Graph は `az graph`（拡張）を使わず、`az rest` で `Microsoft.ResourceGraph/resources` に POST します
- 権限：サブスクリプションの閲覧者かセキュリティ閲覧者（①）、Defender for Endpoint を読めるロール（②）、セキュリティ閲覧者などの Entra ロール（③・ポータル）
- ライセンス：露出管理は Microsoft 365 E5 などに含まれます（試用版でも使えます）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./check-azure.sh` | Defender for Cloud の CSPM のプラン、セキュア スコア、推奨事項の状態、攻撃パスの件数を Resource Graph で数える |
| ② | `./check-mde.sh` | Defender for Endpoint の API で、デバイス（OS・露出レベル・リスク）、露出スコア、構成スコア、推奨事項の件数を読む |
| ③ | `./hunt.sh 1` | `queries.kql` の n 番目のクエリを Microsoft Graph の `runHuntingQuery` で実行する（①ノードの種類、②エッジの種類、③重要な資産、④クラウド リソース、⑤インターネットに公開されたノード） |

③ には委任のアクセス許可 `ThreatHunting.Read.All` が要ります。`az login` のトークンには入っていないので、そのままだと 403 になります。
その場合は、`queries.kql` を Defender ポータルの「ハンティング」⇒「高度なハンティング」（画面の表示は「高度な追求」）に貼って実行してください。
`ThreatHunting.Read.All` を持つトークンがあるときは、`GRAPH_TOKEN` に入れると curl で送ります。

## ポータルで見る場所

security.microsoft.com の左ナビ「露出管理」から開きます。

- 概要：今すぐ解決（パッチ・軽減・修正）と露出の監視
- 攻撃面 ⇒ マップ／攻撃パス
- 露出に関する分析情報 ⇒ 取り組み
- セキュア スコア
- 重要な資産の管理（設定 ⇒ Microsoft Defender XDR）

## 確かめた結果（2026-12-04、Microsoft 365 E5 試用版のテナント）

| 項目 | 結果 |
|---|---|
| Defender for Cloud | Defender CSPM はオフ（基礎 CSPM だけ）。推奨事項は正常 4・異常 7・該当なし 8。攻撃パスは 0 件 |
| Defender for Endpoint | オンボード済みの Windows 2 台（どちらも非アクティブ）、露出スコア 23.6、推奨事項 70 件 |
| 攻撃面マップ | デバイス 2、ID 10（重要な資産 2）、クラウド 36 |
| 攻撃パス | 空のページ |
| イニシアチブ | 12 個。SaaS Security 47%、Identity Security 34%、Endpoint Security と Cloud Security はデータなし |
| セキュア スコア | Microsoft セキュア スコア（M365）47.68%。クラウド セキュア スコアは未使用 |
| 露出グラフ（queries.kql ①〜⑤） | ノード 21 種類（mdcSecurityReco… 944,110、Cve 436,931 が大半）、エッジ 1,149、重要な資産 2、microsoft. で始まるノード 29、インターネットに公開 0 |
| Graph の runHuntingQuery | az login のトークンでは 403（ThreatHunting.Read.All が必要） |

Azure ポータルの Defender for Cloud のセキュア スコア（API では 4 / 4）と、露出管理の Microsoft セキュア スコアは別のスコアです。

## 費用

- 読み取りだけなので追加の費用はありません
- クラウドの攻撃パスを出すには Defender for Cloud の Defender CSPM（有料、課金対象のリソースごと）が要ります

## 片付け

作るものはありません。
