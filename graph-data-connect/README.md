# graph-data-connect

- 記事：https://taiyakiman1125.com/archives/7211

Microsoft Graph Data Connect で、Microsoft 365 のメール（`BasicDataSet_v0.Message_v1` のメタデータの列だけ）を Azure Data Factory のコピー アクティビティで Blob Storage に取り出すスクリプトです。
アプリの資格情報はクライアント シークレットを作らず、Key Vault の中で作った証明書を使います（Data Factory はマネージド ID で Key Vault から読む）。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3。`az datafactory` の拡張は使わず、`az rest` で ARM を呼びます
- Microsoft 365 と Azure のサブスクリプションが同じ Microsoft Entra テナントにあること
- アカウントが 2 つ
  - 開発者（スクリプトを実行する人）：アプリの所有者。Exchange Online のメールボックスと E5 のライセンスが必要。サブスクリプションの所有者（ロールの割り当てをするため）
  - 承認者：グローバル管理者。開発者とは別のアカウント（自分で登録したアプリは自分で承認できない）
- リージョン：Microsoft 365 のデータの場所に対応する Azure リージョン（日本なら東日本か西日本）。既定は `japaneast`

## 手順

| 順番 | どこで | 内容 |
|---|---|---|
| ① | 管理センター | グローバル管理者が「設定」⇒「組織設定」⇒「Microsoft Graph Data Connect」をオンにする |
| ② | `./01-azure.sh` | `rg-gd-demo` にストレージ（共有キー無効、コンテナー `mgdc`）、Data Factory（システム割り当てマネージド ID）、Key Vault（RBAC）を作る |
| ③ | `./02-app.sh` | Entra アプリを作り、Key Vault で作った証明書を資格情報にする。同じ PFX（base64）をシークレット `gd-app-cert-b64` にもコピーする（値は表示しない）。アプリにコンテナーの「ストレージ BLOB データ共同作成者」を付ける |
| ④ | Azure portal | 「Microsoft Graph Data Connect」⇒「追加」で、アプリ・出力先（ストレージの `.blob.core.windows.net`）・データセット `BasicDataSet_v0.Message_v1` と列を登録する |
| ⑤ | 管理センター | グローバル管理者が「設定」⇒「Microsoft Graph Data Connect アプリケーション」で④を承認する |
| ⑥ | `./03-pipeline.sh` | Data Factory にリンクされたサービス（Key Vault・Microsoft 365・Blob）、データセット、パイプラインを作る |
| ⑦ | `./04-run.sh` | パイプラインを実行し、終わるまで待つ（公式の目安は 45 分ほど。2 人分 127 件で約 24 分だった）。終わったら `05-check.sh` を呼ぶ |
| ⑧ | `./05-check.sh` | コピーした件数・時間と、出力ファイルの数・行数・列名を表示する（中身は表示しない） |

取り出す列は `pipeline.py` の `cols`（id・日時・添付の有無・重要度・既読・internetMessageId など 11 列）。件名・本文・アドレスは取りません。④で登録する列と合わせてください。
`DAYS`（既定 30）で、何日前に作成されたメールからを取り出すかを変えられます。

## つまずいた点

- Microsoft 365 のリンクされたサービスで `servicePrincipalEmbeddedCert` に Key Vault の証明書（の裏のシークレット）を参照すると、実行時に `The value of the property 'embeddedCertData' is invalid: 'Value cannot be null.'` で失敗した（約 20 秒）。PFX の base64 を普通のシークレットにコピーして参照すると通った。Blob のリンクされたサービスは証明書の参照のままで通った

## 費用

- Microsoft Graph Data Connect：取り出したオブジェクト 1,000 件あたり約 119 円（Azure Retail Prices API、2026-12）。パイプラインの実行ごとに 1,000 件単位で切り上げるので、少なくても 1 回 約 119 円
- Data Factory：コピーの時間 × DIU（1 DIU・時間 約 40 円）。`dataIntegrationUnits` を 2 にしても 4 で実行され、24 分で 1.73 DIU・時間（約 69 円）だった
- ストレージ・Key Vault：ほぼ 0 円

## 片付け

```bash
./cleanup.sh   # Entra アプリ、リソース グループ、Key Vault（論理削除分も）を消す
```

管理センターでの承認と、Azure portal の Microsoft Graph Data Connect の登録は画面で消してください。
