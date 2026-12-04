# alert-noise-reduction
- 記事：https://taiyakiman1125.com/archives/7120

ブログ「たいやきまんの技術備忘録」の記事「Azure のアラートを減らす：動的しきい値とアラート処理ルール」で使ったスクリプトです。

- 記事：（公開後に URL を記入）

## 前提

- Azure CLI（`az login` 済み、リソース グループを作れる権限）。拡張機能は使いません（アラート処理ルールは `az rest` で作ります）
- bash、curl、python3（Windows は Git Bash で確認しました。先に `export MSYS_NO_PATHCONV=1`）
- 通知先のアクション グループには受信者を入れません。通知が出たか止まったかは、アラートの履歴で確かめます

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| 1 | `bash create.sh` | rg-at-demo（西日本）に App Service F1（Linux）、受信者なしのアクション グループ ag-at、動的しきい値のルール alert-at-dynamic、静的しきい値のルール alert-at-static を作る。アプリ名は `env.txt` に保存 |
| 2 | `bash load.sh 8` | 自分のアプリに 30 回 × 8 組（約 5 分、1 分あたり約 50 回）の要求を送る |
| 3 | `bash check.sh` | 発生したアラートと、抑制されたかどうか（Suppressed）を一覧する。記事の検証では静的のルールが負荷の開始から約 4 分で発生した |
| 4 | `bash apr.sh "2026-12-04T08:55:00" "2026-12-04T12:00:00"` | アラート処理ルール apr-at-maintenance を作る。引数はメンテナンスの開始と終了（日本時間）。作り直すと上書きされる |
| 5 | `bash load.sh 8` のあと `bash history.sh` | 時間帯の中で発生・解決したアラートの履歴に `action groups suppressed` が出る |
| 6 | `apr.sh` で終了を近い時刻にし、その時刻を過ぎてから `bash load.sh 6` | 時間帯の外では `Action group ag-at executed` に戻る |

- アラート処理ルールは、作成や更新から効き始めるまで最大 30 分かかることがあります（記事の検証では約 2 分半で効きました）。
- 動的しきい値のルールは、公式では 3 日間かつ 30 サンプルを集めるまで発火しないとされています（記事の検証では作成から約 11 分で発火しました）。

## 費用

- App Service F1：無料
- メトリック アラート：監視する時系列 1 つにつき月 約 15.9 円、動的しきい値はさらに月 約 15.9 円（西日本、Azure Retail Prices API、2026-12-04 時点）。数日なら数円です

## 片付け

```bash
bash cleanup.sh   # az group delete -n rg-at-demo --yes
```

アラート ルール、アクション グループ、アラート処理ルールも、すべてリソース グループの中にあるので一緒に消えます。発生済みのアラートの記録は 30 日で自動的に消えます。
