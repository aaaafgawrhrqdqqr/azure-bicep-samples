# la-workspace-replication

- 記事：https://taiyakiman1125.com/archives/7142

ブログ「たいやきまんの技術備忘録」の記事「Log Analytics のワークスペース レプリケーションを試す」で使ったスクリプトです。

## 前提

- Azure CLI（`az login` 済み、サブスクリプションの所有者などリソースを作れる権限）。拡張機能は不要です
- bash と python3（Windows は Git Bash で確認しました）
- curl

プライマリは東日本（japaneast）、セカンダリは西日本（japanwest）です。変えるときは各スクリプトのリージョン名を書き換えてください（組み合わせは同じリージョン グループの中だけ）。

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| 1 | `bash create.sh` | リソース グループ rg-wr-demo、ワークスペース law-wr、テーブル Demo_CL、Logs Ingestion 用の DCR dcr-wr を作り、自分に Monitoring Metrics Publisher を付ける |
| 2 | `bash send.sh before` | 有効化の前に 3 件送る（引数は Message 列に入る印） |
| 3 | `bash enable.sh` | 西日本へのレプリケーションを有効にし、状態が Succeeded になるまで表示する |
| 4 | `bash dce.sh` | 有効化で作られたワークスペースの DCE に、DCR を関連付ける |
| 5 | `bash audit.sh` | （任意）クエリの実行リージョンを LAQueryLogs で見るため、監査ログを有効にする |
| 6 | `bash send.sh after` | 有効化と関連付けのあとに 3 件送る |
| 7 | `bash q.sh "<KQL>" secondary` | セカンダリのワークスペースに問い合わせる（`primary` でプライマリ） |
| 8 | `bash status.sh` | レプリケーションの状態と、DCE が向いているリージョンを見る |
| 9 | `bash failover.sh` | 西日本に切り替える（有効化から 24 時間たつまでは拒否される） |
| 10 | `bash failback.sh` | 東日本に戻す |

- `queries.kql` に、確認に使った KQL を置いています。
- 自分へのロールの割り当てが効くまで、`send.sh` は 403 になることがあります。数分おいて送り直してください。

## 費用

- レプリケーションは複製したデータ量に対して課金されます（東日本 57.6719 円/GB、2026 年 12 月の Azure Retail Prices API）。
- 取り込みは Analytics ログの料金です。この手順で送るのは数 KB です。
- ワークスペースとワークスペースの DCE に、時間で増える料金はありません。

## 片付け

```bash
bash cleanup.sh
```

レプリケーションしたワークスペースはそのままでは削除できないので、先にレプリケーションを無効にします。無効化は有効化から 1 時間たつまで拒否されます。
