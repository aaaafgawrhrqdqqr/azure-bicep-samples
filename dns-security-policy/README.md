# dns-security-policy

- 記事：https://taiyakiman1125.com/archives/7242

ブログ「たいやきまんの技術備忘録」の記事「DNS セキュリティ ポリシーで VNet の名前解決をブロック・ログする」で使ったスクリプトです。

## 前提

- Azure CLI（`az login` 済み、リソースを作れる権限）と拡張機能 dns-resolver（`az extension add --name dns-resolver`。1.2.0 で確認）
- bash（Windows は Git Bash で確認しました）

リージョンは東日本（japaneast）です。ポリシー・ドメイン リスト・VNet は同じリージョンに置きます。

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| 1 | `bash create.sh` | リソース グループ rg-ds-demo、VNet vnet-ds、確認用の VM vm-ds（B1s、パブリック IP なし）、プライベート DNS ゾーン ds.internal、Log Analytics ワークスペース law-ds を作る |
| 2 | `bash test.sh` | ポリシーを付ける前の応答を見る（VM の中で 168.63.129.16 に dig） |
| 3 | `bash watch.sh example.com` | （別のターミナルで）応答が変わるまで 5 秒ごとに問い合わせる。適用までの時間を測るとき |
| 4 | `bash policy.sh` | ポリシー dsp-ds、ドメイン リスト 3 つ、ルール 3 つ（許可 100・ブロック 200・アラート 300）、診断設定、VNet リンクを作る |
| 5 | `bash test.sh` | ルールごとの応答を見る |
| 6 | `queries.kql` | Log Analytics で DNSQueryLogs を見る |
| 7 | `bash cleanup.sh` | リソース グループごと削除する |

- run-command は同じ VM で同時に 1 つしか動かないので、`watch.sh` を動かしている間は `test.sh` を実行しないでください。
- ルールのアクションを変えるとき：`az dns-resolver policy dns-security-rule update -g rg-ds-demo --policy-name dsp-ds -n rule-alert --action "{action-type:Block}"`
- リンクを外すとき：`az dns-resolver policy vnet-link delete -g rg-ds-demo --policy-name dsp-ds -n link-vnet-ds --yes`

## 費用

- DNS セキュリティ ポリシーは問い合わせ 100 万件あたり 95.457 円（2026 年 12 月の Azure Retail Prices API、Zone 2 の DNS Security Policy Queries）。この手順の問い合わせは数百件です。
- VM（B1s）は 1 時間あたり 2.1637 円。ほかにディスク、プライベート DNS ゾーン、Log Analytics の取り込み（数 KB）。
- 脅威インテリジェンスのマネージド ドメイン リスト（AzureDnsThreatIntel）は別の料金（DNS Security Policy Domains Managed Domain）があり、この手順では使いません。

## 片付け

```bash
bash cleanup.sh
```
