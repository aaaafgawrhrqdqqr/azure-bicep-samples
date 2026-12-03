# la-dcr-transform

ブログ「たいやきまんの技術備忘録」の記事「DCR の変換で機密の列を取り込む前に消す」で使ったスクリプトと KQL です。

- 記事：https://taiyakiman1125.com/ （公開後にリンクを入れます）

## 前提

- Azure CLI（`az login` 済み、サブスクリプションの所有者などリソースを作れる権限）
- bash と python3（Windows は Git Bash で確認しました）
- curl

送るデータのメール アドレスは example.com と example.org の架空の値です（記事の画面では contoso.com と fabrikam.com を使いました）。

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| 1 | `bash create.sh` | リソース グループ rg-tf-demo、ワークスペース law-tf、テーブル User_CL、変換なし（`source`）の DCR dcr-tf を作り、自分に Monitoring Metrics Publisher を付ける |
| 2 | `bash send.sh before` | 架空のユーザー 3 件を Logs Ingestion API で送る（引数は Message 列に入る印） |
| 3 | `bash q.sh "User_CL \| count"` | 届いたかを確かめる（初回は 10 分ほどかかる） |
| 4 | `bash update.sh` | DCR の変換を `queries.kql` の 2 つ目の変換に書き換える |
| 5 | `bash send.sh after` | 15 分ほど待ってから送る（記事の検証では、書き換えから 5 分後のデータにはまだ効かなかった） |
| 6 | `queries.kql` の 1 つ目のクエリ | 変換の前後を比べる |

- 自分へのロールの割り当てが効くまで、`send.sh` は 403 になることがあります。数分おいて送り直してください。
- `q.sh` は Log Analytics の Query API を呼ぶだけのスクリプトです。ポータルの「ログ」で同じ KQL を実行しても同じです。

## 片付け

```bash
az group delete -n rg-tf-demo --yes
```

DCR へのロールの割り当ても、リソース グループと一緒に消えます。
