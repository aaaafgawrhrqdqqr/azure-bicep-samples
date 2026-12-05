# network-security-perimeter

- 記事：https://taiyakiman1125.com/archives/7472

ブログ「たいやきまんの技術備忘録」の記事「ネットワーク セキュリティ境界とは｜移行と強制モードを実機で確認」で使ったスクリプトです。

ストレージ アカウントと Key Vault をネットワーク セキュリティ境界（Network Security Perimeter）に関連付け、移行モード（Transition、CLI の値は Learning）と強制モード（Enforced）で、手元の PC と ARM のデプロイ（信頼されたサービス）からのアクセスがどう変わるかを、アクセス ログ（NSPAccessLogs）で確かめます。

## 前提

- Azure CLI（`az login` 済み）と nsp 拡張（`az extension add --name nsp`）、Git Bash などの bash、curl、Python 3
- リソース グループ `rg-nsp-demo`、リージョン `japaneast`
- 作成したストレージと Key Vault に、自分へのデータ ロール（Storage Blob Data Contributor、Key Vault Secrets Officer）を付けられること

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | ストレージ（パブリック アクセス有効）、Key Vault（RBAC）、Log Analytics、境界 `nsp-demo`・プロファイル `profile-app` を作り、2 つを移行モードで関連付ける。名前は `env.txt` に書き出す |
| ② | `./logs-setup.sh` | 境界の診断設定（allLogs）を Log Analytics に向け、テスト用の Blob とシークレットを入れる |
| ③ | `./test.sh` | 手元の PC から Blob の一覧とシークレットを取る（移行モードでは通る） |
| ④ | `./mode.sh Enforced` | 2 つの関連付けを強制モードにする → `./test.sh` で拒否されることを見る |
| ⑤ | `./allow-ip.sh` | 手元のグローバル IP（/32）を受信規則 `allow-my-pc` に足す → `./test.sh` で通ることを見る |
| ⑥ | `./trusted.sh setup` | Key Vault を「既定は拒否、信頼されたサービスは許可、テンプレートのデプロイを許可」にする |
| ⑦ | `./trusted.sh` | `kvref.json` をデプロイし、ARM が Key Vault のシークレットを参照できるかを見る（Key Vault の関連付けを `Learning` と `Enforced` で切り替えて 2 回） |
| ⑧ | `./logs.sh` | NSPAccessLogs をカテゴリごとに集計する。ほかのクエリは `queries.kql` |
| ⑨ | `./cleanup.sh` | リソース グループを消す（Key Vault は論理削除の状態で残る） |

## 結果（2026-12-05、東日本）

- 移行モード：通った。ログは `NspPublicInboundResourceRulesAllowed`
- 強制モード：ストレージは HTTP 403、Key Vault は Forbidden（Request was not allowed by NSP rules）。ログは `NspPublicInboundPerimeterRulesDenied`
- IP の受信規則を足すと通った。ログは `NspPublicInboundPerimeterRulesAllowed`（MatchedRule は `allow-my-pc`）
- ARM のデプロイ（信頼されたサービス）は、移行モードでは成功、強制モードでは `KeyVaultParameterReferenceSecretRetrieveFailed` で失敗

## 片付け

`./cleanup.sh` のあと、`az group exists -n rg-nsp-demo` が false であることを確認します。
