# sre-agent

- 記事：https://taiyakiman1125.com/archives/7437

ブログ「たいやきまんの技術備忘録」の記事「Azure SRE Agent とは｜アラートの原因調査と料金を実機で確認」で使ったスクリプトです。

スタートアップ コマンドの設定ミスで App Service（Linux B1）を 503 にし、HTTP 5xx のメトリック アラートから Azure SRE Agent に自動で調べさせるための題材を作ります。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash
- 権限：サブスクリプションかリソース グループの所有者（SRE Agent の作成とロールの割り当てに必要）
- SRE Agent 自体は https://sre.azure.com で作る（スクリプトでは作らない）

## 手順

| 順番 | スクリプト・操作 | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-sre-demo`（西日本）に App Service プラン（Linux B1）、Python のアプリ、Sev2 のメトリック アラート（5 分の Http5xx 合計 > 5、1 分ごと、アクション グループなし）を作る |
| ② | sre.azure.com | エージェントを作る（プロバイダーは Azure OpenAI）。作ったらすぐ「エージェントの消費量」で月の上限を 500 AAU に下げる（作成直後は 10,000 AAU） |
| ③ | sre.azure.com | Azure リソースに `rg-sre-demo` を追加し、インシデントで Azure Monitor を接続。応答プランは Sev2・タイトル `alert-sre`・自律性レベル「レビュー」で作る（既定は「自律」） |
| ④ | `./break.sh` | スタートアップ コマンドを `python app_v2.py`（存在しないファイル）に変えて再起動し、503 を出し続ける |
| ⑤ | `./stop-alert.sh` | アラートが 1 回発火したらすぐ無効にする（自動調査を繰り返させない） |
| ⑥ | sre.azure.com | 「設定」⇒「全般」⇒「SRE エージェントの削除」。停止では常時稼働の課金が止まらない |
| ⑦ | `./cleanup.sh` | エージェントの ID に付いたサブスクリプション範囲の「監視共同作成者」を外し、RG を消す |

`RG`・`LOC`・`PLAN`・`APP`・`ALERT` は環境変数で変えられます。東日本は App Service B1 のクォータが 0 のサブスクリプションがあるため、既定は西日本です。

## 費用（2026-12-05 の実測）

- SRE Agent：1 AAU = 0.1 USD（Retail Prices API で米国東部 15.9095 円）。常時稼働 4 AAU/時は新規の 30 日間だけ免除
- 今回のアクティブ フロー：自動のオンボード チャット 3.93、アラートの自動調査 約 21、チャット 3 回 約 6、合計 30.84 AAU（約 491 円）
- App Service B1（Linux、西日本）：約 3 円/時

## 片付け

sre.azure.com でエージェントを削除してから実行します。

```bash
./cleanup.sh
```
