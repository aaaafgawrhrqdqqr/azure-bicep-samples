# connection-monitor

- 記事：https://taiyakiman1125.com/archives/7340

ブログ「たいやきまんの技術備忘録」の記事「接続モニターで VM の到達性と遅延を監視する」で使ったスクリプトです。

Network Watcher の接続モニターで、VM 間（TCP 22）と外部（learn.microsoft.com への HTTPS）を 30 秒ごとにテストし、
NSG で 22 番を止めてから、Log Analytics に失敗が出るまでと、メトリック アラートが発生するまでの時間を測ります。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3（接続モニターの JSON 作成に使う）
- 権限：サブスクリプションの共同作成者（接続モニターは `NetworkWatcherRG` の `NetworkWatcher_japaneast` の下にできるため、RG の共同作成者だけでは足りません）
- 東日本の Network Watcher が有効なこと（既定で自動的に有効）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-cn-demo`（東日本）に VNet・NSG・VM 2 台（B1s、パブリック IP なし）・Log Analytics ワークスペースを作り、VM に Network Watcher 拡張機能を入れる |
| ② | `./cm.sh` | 接続モニター `cm-cn-demo` を作る（REST の PUT。テスト グループ `tg-vm`：vm-cn-a → vm-cn-b の TCP 22、`tg-web`：vm-cn-a → learn.microsoft.com の HTTPS、どちらも 30 秒ごと） |
| ③ | `./alert.sh` | メトリック アラートを 2 つ作る（`ChecksFailedPercent > 5`、`TestResult >= 3`。どちらも 1 分ごと・1 分の期間） |
| ④ | `./watch.sh` | 30 秒ごとに、最新のテスト結果（Log Analytics）と発生したアラートを表示する（別の端末で動かしたままにする） |
| ⑤ | `./block.sh` | NSG に vm-cn-b の 22 番への受信を拒否する規則を足す（時刻は `changes.log`） |
| ⑥ | `./unblock.sh` | ⑤の規則を消して元に戻す |
| ⑦ | `./cleanup.sh` | 接続モニター（`NetworkWatcherRG` の中）と `rg-cn-demo` を消す |

`queries.kql` は、①テストごとの最新の結果、②失敗の時系列、③経路の結果（`Issues` に原因）、④HTTP テストで受け取った状態コード、の 4 つです。

## 注意

- 宛先を `www.microsoft.com` にした HTTP テストは、状態コード 403 で失敗しました（`TestResultCriterion` は `ValidStatusCode`、`ChecksFailed` は 0）。
  同じ VM から curl で User-Agent を空にして送っても 403、curl の既定の User-Agent なら 200 でした。そのため宛先を learn.microsoft.com にしています。
- 状態コードで失敗したテストは `ChecksFailedPercent` がほぼ 0 のままなので、`ChecksFailedPercent` のアラートでは拾えません。`TestResult` のアラートを使ってください。
- 結果には VM のプライベート IP とリソース ID（サブスクリプション ID を含む）が出ます。共有するときは伏せてください。

## 費用

- 接続モニター：毎月 10 テストまで無料（今回は 3 テスト）。それを超えると 1 テスト 47.73 円／月（東日本、2026 年 12 月の小売価格）
- VM：B1s 2 台を約 30 分で約 2.5 円。ほかにディスクと Log Analytics の取り込み（数 KB）
- メトリック アラート：監視する時系列 10 個までは無料、それを超えると 1 時系列 15.91 円／月
- 合計で約 3 円でした。終わったら `./cleanup.sh` ですぐ消してください
