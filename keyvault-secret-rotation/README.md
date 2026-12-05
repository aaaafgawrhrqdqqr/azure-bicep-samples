# keyvault-secret-rotation

- 記事：https://taiyakiman1125.com/archives/7267

ブログ「たいやきまんの技術備忘録」の記事「Key Vault のシークレットを期限前に自動ローテーション」で使ったスクリプトです。

Key Vault のシークレットの期限が近づいたときのイベント（`Microsoft.KeyVault.SecretNearExpiry`）を Event Grid で Azure Functions に送り、ストレージ アカウントのアクセス キーを自動でローテーションするスクリプトです。
Microsoft Learn の「2 セットの認証資格情報を持つリソースのシークレットのローテーションを自動化する」と同じ考え方（key1 と key2 を交互に再生成する）を、Flex 従量課金の Python 関数と Azure CLI で作ります。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3（zip を作るだけ）
- サブスクリプションでロールの割り当てができること（所有者、またはユーザー アクセス管理者）
- 既定のリソース グループ `rg-kr-demo`、リージョン `japaneast`（`env.sh` で変えられる）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | Key Vault（RBAC）、ローテーションするストレージ、Flex 従量課金の関数アプリ（Python 3.12、システム割り当てマネージド ID）を作る。関数の ID に Key Vault Secrets Officer（キー コンテナー）と Storage Account Key Operator Service Role（回すストレージだけ）、自分に Key Vault Secrets Officer を付ける |
| ② | `./deploy.sh` | `function_app/` を zip にしてリモート ビルドでデプロイし、Key Vault のシステム トピックと、`SecretNearExpiry` だけを関数に送るイベント サブスクリプションを作る |
| ③ | `./test.sh` | ストレージの key1 を、期限を明日にしたシークレット `storageKey` として入れる（タグ CredentialId=key1、ProviderAddress、ValidityPeriodDays=60）。値は表示しない |
| ④ | `./check.sh` | 数分〜15 分後に、バージョンの一覧（作成・期限・CredentialId）と、最新の値がストレージの key1 / key2 のどちらと一致するかを表示する（値はハッシュで比べ、表示しない） |
| ⑤ | `./logs.sh` | Application Insights の traces から、届いたイベントと関数の処理（rotated / skip）を表示する |
| ⑥ | `./cleanup.sh` | リソース グループを消し、Key Vault を purge する |

## 関数がすること（`function_app/function_app.py`）

1. イベントの種類が `Microsoft.KeyVault.SecretNearExpiry` で、トピックがキー コンテナーであることを確かめる
2. イベントの `Version` が今のバージョンと違えば何もしない（再試行や重複で二重に回さない）
3. タグ `CredentialId` が key1 なら key2、key2 なら key1 を再生成する
4. 新しいキーを、期限「今＋`ValidityPeriodDays` 日」とタグ `CredentialId`（新しいキー名）の新しいバージョンとして Key Vault に入れる

タグのないシークレットのイベントは何もせずに終わります。

## 注意

- イベントは期限の 30 日前に出るので、`ValidityPeriodDays` は 31 日以上にします（30 日以下だと、作ったバージョンにすぐ次のイベントが来ます）
- ストレージのキーを再生成すると、そのキーで作ったアカウント SAS は使えなくなります
- 関数アプリの `AzureWebJobsStorage` に使うストレージ（`stkrfunc*`）は回しません。回すのは `stkrtarget*` だけです
- できるならマネージド ID と Entra 認証にして、共有キーそのものを無効にする方が安全です（キーを回す必要がなくなる）

## 実行した結果（2026-12-04、東日本）

- 期限を明日にして入れてから約 12 分半で `SecretNearExpiry` が出て、約 3 秒後に関数が呼ばれた
- 期限 29 日後のシークレットにもイベントが届き、31 日後のものには届かなかった（タグがないので関数は何もしない）
- 関数が失敗している間、Event Grid は 10 秒・30 秒・1 分・5 分・10 分・30 分・1 時間の間隔で送り直した（イベント サブスクリプションの既定は 30 回・1,440 分）
- 直した後の再試行で key2 が再生成され、期限 60 日後・`CredentialId=key2` の新しいバージョンができた。古いバージョンの値（key1）はそのまま使えた
- 費用は 1 円未満の見込み（Flex 従量課金の無料の範囲、Key Vault の操作 1 万回あたり約 4.8 円）

## つまずいた点

- azure-mgmt-storage 25.0.0 で `regenerate_key(rg, account, {"key_name": "key2"})` と辞書で渡すと、キー名が空で送られ `(StorageAccountKeyNameNotValid) Key name  is not valid.` になった。`StorageAccountRegenerateKeyParameters(key_name=...)` で渡す。結果の `.keys` は辞書の `keys()` メソッドになるので `res["keys"]` で取る
