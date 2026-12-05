# copilot-resiliency-agent

- 記事：https://taiyakiman1125.com/archives/7450

ブログ「たいやきまんの技術備忘録」の記事「Azure Copilot 回復性エージェントを試す」で使ったスクリプトです。
ゾーン冗長でない VM とストレージを作り、Azure Copilot の回復性エージェント（プレビュー）で判定・サービス グループ・目標・修正スクリプトを試します。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash
- 回復性エージェントが使えること（Azure Copilot 管理センターの「アクセス管理」で有効にする。グローバル管理者の作業）
- サービス グループを作るなら、ルート サービス グループ（ID はテナント ID）で Service Group Contributor 以上（グローバル管理者がアクセス昇格して付ける）
- 既定のリソース グループ `rg-rs-demo`、リージョン `japaneast`

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | ゾーン指定なしの B1s VM（割り当て解除）と LRS のストレージ アカウントを作る |
| ② | `prompts.txt` | Copilot で「回復性」を選び、順に送る。サービス グループの作成は Resiliency の概要の「Create with Copilot」から |
| ③ | `SA=<名前> ./convert-storage.sh` | ストレージを公式の手順で LRS から ZRS に変換する（開始後は止められない） |
| ④ | `SG=<ID> ./check-sg.sh` | 作られたサービス グループと、メンバーを探すクエリの結果を表示する |
| ⑤ | `SG=<ID> ./cleanup.sh` | リソース グループを消してから、サービス グループを消す |

## 注意

- エージェントが生成したストレージの「変換」CLI は、新しい ZRS のアカウントを作る内容でした。データを残すなら `az storage account migration start` を使います
- ディスクのスクリプトは `--sku Premium_ZRS` でした。Standard SSD のままにするなら `StandardSSD_ZRS` を指定します（VM は割り当て解除）
- VM のスクリプトは、新しい VNet・LB と同じ名前の VM を作り直す内容で、既存の VM を消す手順がありません。そのまま実行しないでください