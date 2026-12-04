# mdca-app-control

- 記事：https://taiyakiman1125.com/archives/7228

Microsoft Defender for Cloud Apps の「アプリの条件付きアクセス制御」で、ブラウザーでの OneDrive（SharePoint Online）のセッションを Defender for Cloud Apps に回し、秘密度ラベル「社外秘」が付いたファイルだけダウンロードを止めるための手順とスクリプトです。

## 前提

- ライセンス：Microsoft Defender for Cloud Apps と Microsoft Entra ID P1（どちらも Microsoft 365 E5 に含まれる）、秘密度ラベルには Microsoft Purview
- 役割：条件付きアクセス ポリシーは条件付きアクセス管理者以上、セッション ポリシーは Defender for Cloud Apps の管理者（グローバル管理者やセキュリティ管理者など）
- Defender for Cloud Apps の Microsoft 365 アプリ コネクタが接続済み（Purview との統合に必要）
- 秘密度ラベル（例：一般・社外秘）がラベル ポリシーで対象ユーザーに発行済み
- セキュリティの既定値群が有効なテナントでは、条件付きアクセス ポリシーを有効にできない
- Azure CLI（`az login` 済み）と Git Bash などの bash。拡張は使わず `az rest` で Microsoft Graph を呼ぶ
- 対象ユーザーの UPN を環境変数 `TARGET_UPN` に入れる（例：`export TARGET_UPN=user1@example.com`）

## 手順

| 順番 | どこで | 内容 |
|---|---|---|
| ① | `./ca-create.sh` | 対象ユーザー 1 人・Office 365 SharePoint Online・ブラウザーだけを対象に、MFA を求め、セッションを「アプリの条件付きアクセス制御を使う（カスタム ポリシー）」にする条件付きアクセス ポリシーを作る |
| ② | ブラウザー | 対象ユーザーで office.com か OneDrive に一度サインインする（Defender ポータルの「設定」⇒「Cloud Apps」⇒「アプリの条件付きアクセス制御アプリ」に Microsoft OneDrive for Business が出る） |
| ③ | OneDrive | 対象ユーザーで Word の文書を 2 つ作り、片方に「社外秘」、もう片方に「一般」のラベルを付ける |
| ④ | Defender ポータル | 「Cloud Apps」⇒「ポリシー」⇒「ポリシー管理」⇒「条件付きアクセス」タブ ⇒「ポリシーの作成」⇒「セッション ポリシー」。セッション制御の種類「ファイル ダウンロードの制御（検査を含む）」、アクティビティの条件：ユーザー＝対象ユーザーだけ（アプリの条件は付けない。Office 365 SharePoint Online を選ぶと OneDrive のダウンロードに当たらなかった）。テンプレートの既定のデバイスの条件（Intune 準拠・ハイブリッド参加済みを除く）は外す。ファイルの条件：秘密度ラベル＝社外秘、検査方法：なし、アクション「ブロック」。作成時に「条件付きアクセス ポリシーがありません」と出ても「確認」で進める |
| ⑤ | Chrome | ④から 20 分ほど置き、サインアウトしてから対象ユーザーでサインインし直し、2 つのファイルをダウンロードする（「アクセスは監視されています」の画面のあと、URL に `.mcas.ms` が付く） |
| ⑥ | `./signins.sh 30` | 直近 30 分の SharePoint Online へのサインイン（非対話を含む）と条件付きアクセスの結果を見る（反映は数分遅れ）。効いたポリシー名とセッション制御は、Entra 管理センターのサインイン ログの「条件付きアクセス」タブで見る |
| ⑦ | Defender ポータル | 「Cloud Apps」⇒「アクティビティ ログ」で、ブロックされた Download file と一致したポリシーを見る |

`POLICY_NAME` は環境変数で変えられます。サインイン ログにはユーザーの情報が出るので、結果を共有するときは伏せてください。

## 費用

- Azure のリソースは作らないので 0 円（ライセンスは別）

## 片付け

```bash
./ca-delete.sh
```

- Defender ポータルで、④のセッション ポリシーを削除する
- 試したファイルは OneDrive から削除する
- セキュリティの既定値群を無効にしていたときは、Entra 管理センターの「概要」⇒「プロパティ」⇒「セキュリティの既定値群の管理」で有効に戻す
