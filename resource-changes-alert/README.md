# resource-changes-alert

- 記事：https://taiyakiman1125.com/archives/7254

ブログ「たいやきまんの技術備忘録」の記事「Resource Graph でリソースの変更をアラートにする」で使ったスクリプトです。

Azure Resource Graph の変更履歴（`resourcechanges`）を、Log Analytics ワークスペースの `arg("")` でログ検索アラートにし、アクティビティ ログ アラートと発生までの時間を比べるスクリプトです。
危険な値への変更（NSG で Internet からの受信を許可、Blob のパブリック アクセスを許可）を CLI で行い、`resourcechanges` に出た時刻と、各アラートが発生した時刻を記録します。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3（ルールの JSON 作成に使う）
- 権限：サブスクリプションの所有者、またはリソース グループの共同作成者＋ロールの割り当て（マネージド ID にロールを付けるため）
- Resource Graph のアラート（Log Analytics との統合）はパブリック プレビューです

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-rc-demo`（東日本）にストレージ アカウント、NSG、Log Analytics ワークスペースを作る（名前は `.state` に保存） |
| ② | `./alerts.sh` | アラート ルールを 3 つ作る（下の表）。ロールの反映を待つため、③まで 5 分ほどあける。2 回目の実行はアクティビティ ログ アラートの作成で「既にある」と止まる |
| ③ | `./change.sh` | NSG に Internet からの 22 番を許可する規則を追加し、Blob のパブリック アクセスを許可する（時刻は `changes.log`） |
| ④ | `./watch.sh` | 30 秒ごとに、`resourcechanges` の件数と、発生したアラート（名前・時刻・状態）を表示する |
| ⑤ | `./revert.sh` | 元に戻す（アラートの条件には当たらない）。もう一度試すときは ③ から |

| ルール | 種類 | マネージド ID のロール |
|---|---|---|
| `sqr-rc-arg-reader` | ログ検索アラート（`alert.kql`、5 分ごと） | RG の閲覧者＋ワークスペースの Log Analytics 閲覧者 |
| `sqr-rc-arg-noreader` | 同じクエリ | ワークスペースの Log Analytics 閲覧者だけ |
| `ala-rc-nsgrule` | アクティビティ ログ アラート（NSG の規則の書き込み、成功） | なし |

`queries.kql` は、①変更を 1 行ずつ（Resource Graph エクスプローラー用）、②アラート用（`alert.kql` と同じ）、③新しく作られたリソース、の 3 つです。
②と③はワークスペースの「ログ」で実行します。`arg("")` の中では `mv-expand` が 0 件になるので、②はキーを直接指定するか `extract` で値を取り出しています。

`changedBy` にはサインインした人のメール（UPN）が、NSG の規則の `id` にはサブスクリプション ID が出ます。結果を共有するときは伏せてください。

## 費用

- ログ検索アラート（5 分ごと）：1 ルール 238.64 円／月（東日本、2026 年 12 月の小売価格）。2 ルールを 2 時間動かして約 1.3 円
- アクティビティ ログ アラート：料金なし（Azure Monitor の価格のページ）
- Resource Graph の変更履歴：追加の費用なし
- ストレージ アカウントと NSG：データを置かないので、ほぼ 0 円

## 片付け

```bash
az group delete -n rg-rc-demo --yes --no-wait
rm -f .state changes.log rule-*.json
```

アラート ルールのシステム割り当てマネージド ID は、ルールと一緒に消えます。ロールの割り当ては RG とワークスペースのスコープなので、RG の削除で消えます。
