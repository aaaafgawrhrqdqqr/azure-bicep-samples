# change-analysis

- 記事：https://taiyakiman1125.com/archives/7170

Azure Resource Graph の変更履歴（`resourcechanges`、ポータルの「変更分析」）で、ストレージ アカウントの設定変更が「何が・いつ・誰が」記録されるか、出るまでの時間を確かめるスクリプトです。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3（クエリの JSON 作成に使う）
- Resource Graph は `az graph`（拡張）を使わず、`az rest` で `Microsoft.ResourceGraph/resources` に POST します
- 権限：リソース グループの共同作成者（変更履歴は読み取りできるリソースの分だけ返る）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-ch-demo`（西日本）に Standard LRS のストレージ アカウントを作る（名前は `.state` に保存） |
| ② | `./change.sh` | タグの追加、Blob のパブリック アクセスを許可、共有キー アクセスを無効、の 3 つを変える（時刻は `changes.log`） |
| ③ | `./wait.sh` | タグを 1 つ変え、`resourcechanges` に出るまでの秒数を 5 秒ごとに照会して測る |
| ④ | `./query.sh 1` | `queries.kql` の n 番目のクエリを実行する（①変更を 1 行ずつ、②作成・削除、③パブリック アクセスが有効になった変更、④誰が・どのクライアントで、⑤リソース グループの変更） |

`RG`・`LOC`・`STG` は環境変数で変えられます。`changedBy` にはサインインした人のメール（UPN）が出るので、結果を共有するときは伏せてください。

ポータルでは、検索バーで「変更分析」（Change Analysis）を開くと同じ変更が見られます。`queries.kql` は Resource Graph エクスプローラーにそのまま貼れます。

## 費用

- Resource Graph の変更分析は追加の費用なし
- ストレージ アカウントはデータを置かないので、ほぼ 0 円（Hot LRS の容量は 1 GB・月あたり約 3.2 円）

## 片付け

```bash
az group delete -n rg-ch-demo --yes --no-wait
rm -f .state changes.log
```

削除した記録（Delete）も、14 日間は `resourcechanges` に残ります。
