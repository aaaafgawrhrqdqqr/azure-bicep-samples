# copilot-troubleshooting-agent

- 記事：https://taiyakiman1125.com/archives/7420

ブログ「たいやきまんの技術備忘録」の記事「Azure Copilot トラブルシューティング エージェントとは｜VM で試す」で使ったスクリプトです。
安い Ubuntu VM にわざと問題を 3 つ起こし、Azure Copilot のトラブルシューティング エージェントに日本語と英語で聞きます。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、ssh
- Azure Copilot でトラブルシューティング エージェントが選べること（管理者が無効にしていないこと）
- 既定のリソース グループ `rg-ts-demo`、リージョン `japaneast`、VM 名 `vm-ts-linux`（環境変数 `RG`、`LOC`、`VM` で変えられる）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | B1s の Ubuntu VM を作り、SSH を自分のパブリック IP からだけ許可する |
| ② | `./break-nsg.sh` | NSG に優先度 100 で 22 番を拒否するルールを足す（SSH がタイムアウト） |
| ③ | `prompts.txt` の ① | VM の画面で Copilot を開き、トラブルシューティングを選んで聞く |
| ④ | `./break-ssh.sh` | 拒否ルールを消し、ゲストの ssh.service を止める（Connection refused） |
| ⑤ | `prompts.txt` の ② | 新しいチャットで聞く |
| ⑥ | `./cpu-load.sh` | SSH を戻し、ゲストで 40 分間 CPU を使い続ける |
| ⑦ | `prompts.txt` の ③ | 5 分ほど待ってから新しいチャットで聞く |
| ⑧ | `./cleanup.sh` | リソース グループを消す |

## 注意

- エージェントが出す CLI はそのまま実行しないでください。記事の検証では、拒否ルールに負ける優先度の Allow や、送信元を 0.0.0.0/0 にする提案が出ました
- 回答の中にサブスクリプション ID や接続元のパブリック IP が表示されます。画面を共有するときは注意してください
- サポート リクエストの作成は、サブスクリプションのサポート プランによっては案内だけになります
