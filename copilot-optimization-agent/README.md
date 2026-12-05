# copilot-optimization-agent

- 記事：https://taiyakiman1125.com/archives/7393

ブログ「たいやきまんの技術備忘録」の記事「Azure Copilot 最適化エージェントを試す」で使ったスクリプトです。
ほとんど使わない VM を 1 台作り、Azure Copilot の最適化エージェント（プレビュー）に聞いてから、生成された Azure CLI の手順でサイズを下げます。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash
- Azure Copilot の最適化エージェントが使えること（Azure Copilot 管理センターの「アクセス管理」で有効にする。グローバル管理者の作業）
- 既定のリソース グループ `rg-op-demo`、リージョン `japaneast`（環境変数 `RG`、`LOC` で変えられる）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | B2s の Ubuntu VM（パブリック IP なし）を作り、Advisor のコスト推奨の件数と VM の ARM リソース URI を表示する |
| ② | `prompts.txt` | Azure portal の Copilot で「最適化」を選び、上から順に送る |
| ③ | `./resize.sh` | エージェントが生成した CLI と同じ手順で、VM を Standard_B1s に変える（停止を伴う） |
| ④ | `./cleanup.sh` | リソース グループを消す |

## 注意

- 作った当日は Advisor のコスト推奨が出ないため、エージェントも「推奨事項は見つかりませんでした」と答えます。VM の推奨は直近 7 日の使用率で判定されます
- サイズ変更は VM を止めます。本番の VM では時間を決めて行ってください