# power-automate-azure
n- 記事：https://taiyakiman1125.com/archives/7218

Microsoft 365 のライセンス（E3／E5 など）に含まれる Power Automate は **標準コネクタだけ** 使えます。
HTTP や Azure Blob Storage などは **プレミアム** なので、Microsoft 365 のライセンスだけでは Power Automate から Azure を直接呼べません。

このフォルダーは、標準コネクタの範囲で Microsoft Forms → Power Automate → SharePoint リストまで流し、
そこから先を Azure Logic Apps（従量課金）が受けて Azure Blob Storage に JSON を置く構成を作るスクリプトです。
Blob への書き込みは Logic Apps のマネージド ID で行い、ストレージの共有キーと SAS は使いません。

```
Forms ──(標準)── Power Automate ──(標準)── SharePoint リスト
                                              │ 3 分ごとに確認（Logic Apps の SharePoint コネクタ）
                                              ▼
                                   Logic Apps（la-pf-sp）──HTTP＋マネージド ID──▶ Blob（forms/sharepoint/）
外部のシステム ──HTTPS（署名つき URL）──▶ Logic Apps（la-pf-http）──────────────▶ Blob（forms/http/）
```

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3、curl
- 拡張機能は使いません（ロジック アプリは `az rest` で作ります）
- 権限：リソース グループの所有者（ロールの割り当てを作るため）
- Microsoft 365 側：Forms・SharePoint・Power Automate が使えるライセンス（Microsoft 365 E3／E5 など）

## 手順

| 順番 | スクリプト／操作 | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-pf-demo`（東日本）に、共有キー無効のストレージ アカウントとコンテナー `forms`、要求トリガーのロジック アプリ `la-pf-http` を作り、マネージド ID に「ストレージ BLOB データ共同作成者」を付ける |
| ② | `./test-http.sh` | `la-pf-http` を curl で呼ぶ（正しい本文は 201、`title` がない本文はスキーマ検証で 400）。最後に Blob の一覧と中身を出す |
| ③ | SharePoint（ブラウザー） | サイトにリスト `pf-requests` を作り、列 `Comment`（1 行テキスト）を足す。リストの設定の URL から List ID（GUID）を控える |
| ④ | Forms と Power Automate（ブラウザー） | フォーム（質問 2 つ：件名・内容）を作り、Power Automate で「新しい応答が送信されるとき」→「応答の詳細を取得する」→ SharePoint「項目の作成」のフローを作る（すべて標準コネクタ） |
| ⑤ | `SITE_URL=… LIST_ID=… ./create-sp.sh flow` | 仮の SharePoint API 接続（未承認）と、**無効の状態**のロジック アプリ `la-pf-sp`（3 分ごとにリストの新しいアイテムを確認 → Blob に JSON を置く）を作る。無効なのでポーリングの課金はまだ起きない |
| ⑥ | ポータル | `la-pf-sp` ⇒「ロジック アプリ デザイナー」⇒ トリガー「When an item is created」⇒「接続の変更」⇒「新しく追加」⇒ サインイン ⇒ サイトとリストを確かめて「保存」。新しい接続（例 `sharepointonline-1`）ができ、`la-pf-sp` はそれを使う |
| ⑦ | `./create-sp.sh enable` | `la-pf-sp` が使う接続が Connected か確かめてから、有効にする |
| ⑧ | Forms に回答 → `./runs.sh la-pf-sp` → `./list.sh` | トリガーの確認（Skipped／Succeeded）と実行、Blob の中身を見る。終わったら `./create-sp.sh disable` |

※ ARM で作った API 接続を、ポータルの「API 接続」⇒「接続の編集」⇒「承認」で承認しようとすると、保存のときに BadRequest（confirmConsentCode の失敗）になりました。
そのため、接続はデザイナーの中で新しく作ります（公式も、OAuth の接続はワークフロー デザイナーで承認する方法を案内しています）。
⑥のあとに `./create-sp.sh flow` を実行し直すと、仮の接続に戻ってしまうので注意してください。

`RG`・`LOC`・`CONTAINER` は環境変数で変えられます。
要求トリガーの呼び出し URL には署名（`sig`）が入るので、スクリプトは変数に入れるだけで表示しません。

## 費用

- ストレージ アカウント：JSON が数件なのでほぼ 0 円
- Logic Apps 従量課金：組み込み操作（要求トリガー、HTTP、応答）はサブスクリプションごとの無料枠の中。
  SharePoint トリガーは標準コネクタで、**新しいアイテムがなくても 1 回の確認ごとに課金**（東日本 0.0207 円／回、2026 年 12 月）。
  3 分ごとなら 1 日 480 回で約 10 円。試し終わったら `./create-sp.sh disable` で無効にするか消す
- Power Automate：Microsoft 365 のライセンスの範囲（標準コネクタだけ）なので追加の費用なし

## 片付け

```bash
az group delete -n rg-pf-demo --yes --no-wait
rm -f .state
```

Microsoft 365 側（フロー、フォーム、SharePoint リスト）は、それぞれの画面で削除してください。
