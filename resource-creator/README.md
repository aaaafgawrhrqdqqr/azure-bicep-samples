# リソースの作成日と作成者を調べる

ブログ記事「Azureのリソースを誰がいつ作ったか｜作成日と作成者の調べ方」の検証に使ったファイルです。

| ファイル | 内容 |
|---|---|
| main.bicep | ストレージ、マネージドID、VNet、NSGを作る（どれも0円か数円） |
| poll2.sh | NSGを作り、アクティビティ ログとResource Graphの変更履歴に出るまでの秒数を測る |
| policy-rule.json | 作成日時のタグ（createdOn）を付けるAzure Policyのルール（modify） |

```bash
az group create -n rg-rcrt-demo -l japaneast
az deployment group create -g rg-rcrt-demo -f main.bicep

# 作成日時（createdTime）
az rest --method get --url "https://management.azure.com/subscriptions/<サブスクリプションID>/resourceGroups/rg-rcrt-demo/resources?\$expand=createdTime&api-version=2021-04-01"

# 作成者（90日以内）
az monitor activity-log list -g rg-rcrt-demo --offset 1d --query "[].{op:operationName.value, caller:caller}"

# 作成者（14日以内）
az graph query -q "resourcechanges | where properties.changeType == 'Create' | project properties.changeAttributes.changedBy"

# 終わったら消す
az group delete -n rg-rcrt-demo --yes
```

policy-rule.json の `<TAG_CONTRIBUTOR_ROLE_ID>` は、組み込みロール「タグ共同作成者」のIDに置き換えます。

```bash
az role definition list --name "Tag Contributor" --query "[0].name" -o tsv
```
