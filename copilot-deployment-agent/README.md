# copilot-deployment-agent

- 記事：https://taiyakiman1125.com/archives/7407

ブログ「たいやきまんの技術備忘録」の記事「Azure Copilot デプロイ エージェントとは｜IaC の出来を検証」で使ったファイルです。
Azure Copilot のデプロイ エージェントに 2 つの構成を頼み、生成された Bicep・Terraform（`generated/`）と、依頼どおりに直したもの（`fixed/`）を並べています。

## 前提

- Azure CLI（`az login` 済み）、Terraform 1.5 以上、Git Bash などの bash
- Azure Copilot でデプロイ エージェントが使えること（Azure Copilot 管理センターの「アクセス管理」で管理される）
- 既定のリソース グループ `rg-dp-demo`、リージョン `japaneast`（環境変数 `RG`、`LOC` で変えられる）

## 中身

| フォルダー・ファイル | 内容 |
|---|---|
| `prompts.txt` | エージェントに送った文（試験 1：Bicep、試験 2：Terraform） |
| `generated/bicep` | 試験 1 で生成された Bicep（そのまま）。プランが Windows（`reserved: false`）、ロールの割り当てが main から外れている |
| `generated/terraform` | 試験 2 で生成された Terraform（そのまま）。NSG が SSH を許可、既存の RG を新規作成、秘密鍵を生成して state と Key Vault に保存 |
| `fixed/bicep` | Linux のプラン、Python 3.14、Web アプリの後にロールを割り当てる形に直したもの |
| `fixed/terraform` | 既存の RG を data で参照、受信は拒否だけ、公開鍵を変数で渡す形に直したもの |
| `check.sh` | lint・validate・what-if、直した Terraform の apply と片付け |

## 手順

| 順番 | コマンド | 内容 |
|---|---|---|
| ① | `./check.sh lint` | 生成版と直した版の Bicep を lint する |
| ② | `./check.sh validate`（`SKU=B1` も可） | 直した Bicep を作る前に検証する。App Service のクォータが 0 のサブスクリプションでは `SubscriptionIsOverQuotaForSku` で止まる |
| ③ | `SSH_PUB=~/.ssh/id_rsa.pub ./check.sh tf-apply` | RG を作り、直した Terraform で VNet・NSG・NIC・VM（Standard_B1s）を作って、NIC の有効な受信規則を表示する |
| ④ | `SSH_PUB=~/.ssh/id_rsa.pub ./check.sh cleanup` | Terraform のリソースと RG を消す |

## 注意

- `generated/` は比較用です。生成されたままですが、GUID（ロール定義 ID と固定の割り当て名）は公開用に `<...>` に置き換えています。そのままデプロイしないでください（Terraform の版は SSH をどこからでも許可し、秘密鍵を state に平文で残します）
- VM は動かしている間、料金がかかります（東日本の B1s で 1 時間あたり約 2.2 円、2026-12-05 時点）
