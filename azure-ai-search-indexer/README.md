# AI Searchのインデクサーの実行と状態の検証用

記事：https://taiyakiman1125.com/archives/13138

## 手順
1. `create.sh` … rg-idxr-demo（東日本）に AI Search（Free）とストレージ アカウントを作り、`docs` コンテナーに doc1〜3.json を置く。データ ソース `ds-blob` とインデックス `ix-docs` を REST で作る（キーは画面に出さない）。
2. `idx.sh [maxFailedItems]` … インデクサー `ix-idxr`（parsingMode=json）を作る／更新する。作成と同時に1回目が走る。
3. `st.sh [件数]` … 状態の取得で、最上位の status と実行履歴（新しい順）の status・件数・エラーを出す。
4. 実行・リセット（`. ./env.sh` のあと）：
```bash
rest POST /indexers/ix-idxr/run           # Free は 180 秒に 1 回（早いと 429）
rest POST /indexers/ix-idxr/reset         # 変更の追跡を消すだけ。処理は次の run
echo '{"documentKeys":["<キー>"]}' > tmp/rd.json
rest POST /indexers/ix-idxr/resetdocs tmp/rd.json 2026-11-01-preview
rest GET '/indexes/ix-docs/docs'          # 検索インデックスの中身
```
5. 確かめたこと：変更なしの実行は 0 件。壊れた JSON（`{"title":"broken", "body": `）を置くと、maxFailedItems が -1 でも実行全体が transientFailure になり、インデクサーの PUT も 400。Blob を消してもドキュメントは残る（リセットして実行しても残る）。

## 片付け
```bash
az group delete -n rg-idxr-demo --yes
```

## 費用の目安
AI Search は Free、ストレージは数 KB なので 1 円未満。Free はサブスクリプションに 1 つだけ。
