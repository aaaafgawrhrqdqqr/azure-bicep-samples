- 記事：https://taiyakiman1125.com/archives/7507

# Azure Storage Actions（ストレージ タスク）を試す


東日本のストレージ アカウントに条件の違う BLOB を 40 個置き、ストレージ タスクで「名前が .log・タグ env=dev・作成時刻が指定より前」の BLOB だけをクール層にしてタグを付けます。

## 手順
1. `./setup.sh` … リソース グループ `rg-sa-demo`、ストレージ アカウント、イベントを受けるキュー `sa-events` と Event Grid の購読を作る（最後に `SA=...` を表示）
2. `SA=<名前> ./seed.sh 1` … BLOB を 36 個置く。1〜2 分あけて `SA=<名前> ./seed.sh 2` … 後から 4 個置く
3. ポータルで「Storage Actions」→「作成」。条件と操作は次のとおり（作成時刻は 1 と 2 の間の時刻）
   - IF：BLOB 名が `.log` で終わる AND タグ値 `env` = `dev` AND 作成時刻が指定より前
   - THEN：BLOB 層の設定（クール）、BLOB タグの設定（`tiered` = `cool`）
   - 「プレビュー条件」で data コンテナーを選ぶと、一致する BLOB が If と表示される（無料）
4. 割り当て：対象のアカウント、ロール Storage Actions Blob Data Operator、含める `data/`、除外 `data/logs/keep/`、1 回実行する、レポートは `reports` コンテナー
5. `SA=<名前> ./poll.sh <割り当て名>` … 実行レポートが出るまで待つ。`SA=<名前> ./events.sh` … キューに届いたイベントを見る

実行は 1 回 0.25 USD（東日本、2026年12月）。モック実行も実行の料金はかかります。

## 片付け
```
az group delete -n rg-sa-demo --yes
```
ストレージ タスクのマネージド ID に付けたロールの割り当ては、ストレージ アカウントのスコープなので一緒に消えます。
