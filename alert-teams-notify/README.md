# alert-teams-notify

ブログ「たいやきまんの技術備忘録」の記事「Azure Monitor のアラートを Teams のチャネルに通知する」で使ったスクリプトです。
App Service の 5xx でメトリック アラートを起こし、アクション グループ → ロジック アプリ（アダプティブ カードに組み立て）→ Teams のワークフローの Webhook の順に、チャネルへ投稿します。

- 記事：https://taiyakiman1125.com/archives/7204

## 前提

- Azure CLI（`az login` 済み、リソース グループを作れる権限）。拡張機能は使いません（ロジック アプリは `az rest` で作ります）
- bash、curl、python（Windows は Git Bash で確認しました。先に `export MSYS_NO_PATHCONV=1`）
- Teams で、投稿先のチャネルにワークフローを作れること（手順 3）
- Webhook の URL は秘密です。画面に出したり、ファイルに保存したりしないでください。スクリプトには環境変数 `TEAMS_WEBHOOK_URL` で渡します

## 手順

| 順番 | 操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | rg-tn-demo（西日本）に App Service F1（Linux、`/err` で 500 を返す `app/`）、ロジック アプリ la-tn（従量課金）、受信者なしのアクション グループ ag-tn、メトリック アラート alert-tn-5xx（1 分ごと、5 分の Http5xx 合計 > 5、自動で解決）を作る。アプリ名は `env.txt` に保存 |
| 2 | `bash test-card.sh`、`bash test-card.sh sample-resolved.json` | 公式のサンプルと同じ形（共通アラート スキーマ）の発火・解決を、ロジック アプリに送る。組み立てたアダプティブ カードを表示する（まだ Teams には送らない） |
| 3 | Teams の「ワークフロー」 | 投稿先のチャネルで「Webhook アラートをチャネルに送信する」のテンプレートからワークフローを作り、Webhook の URL をコピーする |
| 4 | `export TEAMS_WEBHOOK_URL='…'` のあと `bash connect-teams.sh` | URL をロジック アプリのパラメーター teamsUrl（securestring）に入れ、アクション グループにロジック アプリの受信者（共通アラート スキーマ）を足す |
| 5 | `bash load.sh 20` | `/err` に 1 秒に 1 回、20 回の要求を送る。送り始めの時刻を控える |
| 6 | `bash history.sh`、`bash runs.sh` | アラートの発火・解決の時刻と、ロジック アプリが Teams に POST した時刻（日本時間）を表示する |

`make-workflow.py` はロジック アプリの定義（カードの形）を作ります。カードの項目を変えるときはここを直して `create.sh` の ② だけ実行し直してください。

`connect-direct.sh` は比較用です。アクション グループの Webhook から、ワークフローの URL へ直接送ります（ロジック アプリを通さない）。

## 記事の検証での結果（2026-12-04、西日本）

| 項目 | 発火 | 解決 |
|---|---|---|
| アラートの時刻 | 送り始めから 4 分 06 秒 | 送り終わりから 10 分 37 秒 |
| ロジック アプリの POST | アラートの 2 秒後 | アラートの 2 秒後 |
| Teams の表示 | POST と同じ分（11:51） | POST と同じ分（11:57） |

- Teams につなぐ前の 1 回目（POST なし）も、発火は送り始めから 3 分 48 秒、解決は送り終わりから 10 分 06 秒、ロジック アプリはアラートの 2 秒後に動きました。
- `connect-direct.sh` で直接送ったほうは、テンプレートのフローが「Property 'type' must be 'AdaptiveCard'」で失敗し、チャネルには何も出ませんでした（アラートの JSON に attachments がないため）。

## 費用（西日本、Azure Retail Prices API、2026-12-04 時点）

| もの | 料金 |
|---|---|
| App Service F1 | 無料 |
| メトリック アラート | 監視する時系列 1 つにつき月 約 15.9 円（価格 API では最初の 10 個は 0 円） |
| ロジック アプリ（従量課金） | 組み込みアクション 1 回 約 0.0048 円（価格 API では最初の 4,000 回は 0 円）。1 回の通知でトリガーを含め 4 回（Teams に送るとき） |
| アクション グループの Webhook | 価格 API では最初の 10 件の単位が 0 円 |
| Teams のワークフロー | テンプレートと Teams Webhook トリガーはプレミアム ライセンス不要（公式） |

数時間なら合計 0〜数円です。

## 片付け

```bash
bash cleanup.sh   # az group delete -n rg-tn-demo --yes
```

ロジック アプリ、アクション グループ、アラート ルールもリソース グループの中にあるので一緒に消えます。
Teams のワークフローは Azure の外にあるので、Teams の「ワークフロー」から削除してください（削除すると Webhook の URL も使えなくなります）。
