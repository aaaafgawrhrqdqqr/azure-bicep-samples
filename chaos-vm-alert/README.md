# chaos-vm-alert

- 記事：https://taiyakiman1125.com/archives/7260

ブログ「たいやきまんの技術備忘録」の記事「Chaos Studio で VM を止めてアラートを確かめる」で使ったスクリプトです。

Azure Chaos Studio のワークスペース（今のリソース モデル）で VM を 3 分止め、種類の違う 3 つのアラート（メトリック、アクティビティ ログ、Resource Health）が鳴るかと、鳴るまでの時間を確かめるスクリプトです。

## 前提

- Azure CLI 2.92 以降（`az login` 済み）、Git Bash などの bash
- `az extension add --name chaos`（プレビューの拡張機能。ワークスペースとシナリオの操作に使う）
- `az provider register --namespace Microsoft.Chaos`（初回だけ）
- 権限：リソース グループの所有者（ワークスペースの ID にロールを付けるため）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-cx-demo`（東日本）に Ubuntu の VM（Standard_B1s、パブリック IP なし）と、アラート 3 つを作る |
| ② | `./workspace.sh` | `az chaos setup` でワークスペースを作る（スコープは RG、システム割り当て ID に閲覧者、リソースの検出） |
| ③ | `./scenario.sh` | VM を止めるだけのカスタム シナリオ（`actions.json`、`parameters.json`）と構成（3 分）を作り、検証して足りない権限を付ける |
| ④ | `./run.sh` | もう一度検証してから実行する（実行 ID は `.state`） |
| ⑤ | `./watch.sh` | 20 秒ごとに、実行の状態、VM の電源状態、発火したアラートを表示する |
| ⑥ | `./cleanup.sh` | RG ごと消し、ID のロール割り当てが残っていないか確かめる |

`RG`・`LOC`・`VM`・`WS` は環境変数で変えられます。③の権限の付与のあと、検証が通るまで数分かかることがあります（`RequiresAttention` のあいだは待つ）。

アラートにはアクション グループを付けていません。通知が要るときは、各アラートにアクション グループを足してください。

## 費用

- Chaos Studio：アクションが動いた分数で課金（価格 API で 1 アクション分 15.9095 円、東日本）。3 分の停止 1 回で約 48 円
- VM（Standard_B1s）：約 2.2 円/時。止めているあいだも割り当ては解除されない（powerOff）
- アラート：メトリック アラートは監視する時系列が 10 個までは 0 円（価格 API の Alerts Metric Monitored）。アクティビティ ログと Resource Health のアラートは無料

## 片付け

```bash
./cleanup.sh
```
