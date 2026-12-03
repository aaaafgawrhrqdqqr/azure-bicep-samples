# la-protected-custom-role

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics の保護されたテーブルをカスタム ロールで読ませる」で使ったスクリプトと KQL です。

- 記事：https://taiyakiman1125.com/archives/6964

## 前提

- Azure CLI（`az login` 済み。リソース グループ、ロールの割り当てを作れる権限。記事の検証ではサブスクリプションの所有者）
- bash と python3、curl（Windows は Git Bash で確認しました）
- 読ませる側のユーザー（ほかに Azure のロールを持たないテスト ユーザー）。UPN を環境変数に入れておきます。

```bash
export TARGET_UPN=<読ませるユーザーの UPN>
```

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | rg-cr-demo、law-cr、テーブル Secret_CL と Normal_CL、DCR dcr-cr を作る |
| 2 | `bash send.sh` | 2 つのテーブルに 10 件ずつ送る |
| 3 | `bash protect.sh` | Secret_CL の保護レベルを Protected にする（api-version 2026-03-01） |
| 4 | `bash role.sh` | tables/data/read を持つカスタム ロール「Protected Table Reader (demo)」を作る |
| 5 | `bash assign.sh` | 読ませるユーザーに、「Secret_CL かつ Protected」の条件付きでカスタム ロールを割り当てる |
| 6 | ポータル：読ませるユーザーで「ログ」 | `queries.kql` のクエリで Secret_CL だけが返ることを確かめる（記事では約 15 分） |
| 7 | （比べるとき）`bash assign-reader.sh` | Log Analytics Data Reader も一緒に持たせると、記事の検証では両方のテーブルとも返らなくなった |

- `send.sh` は Logs Ingestion API でテスト データを送ります。自分への Monitoring Metrics Publisher の割り当てが効くまで 403 になることがあるので、数分おいて送り直してください。新しいテーブルへの初回の取り込みは 10 分ほどかかります。
- `q.sh "<KQL>"` は、実行した人（管理者）の権限で Query API を呼びます。読ませるユーザーの見え方は、そのユーザーでポータルの「ログ」を開いて `queries.kql` のクエリを実行して確かめます。
- ロールの割り当てや設定を変えてから結果が変わるまで、10〜15 分ほどかかることがあります。

## 片付け

```bash
SUB=$(az account show --query id -o tsv)
az role definition delete --name "Protected Table Reader (demo)" --scope "/subscriptions/$SUB/resourceGroups/rg-cr-demo"
az group delete -n rg-cr-demo --yes
```
