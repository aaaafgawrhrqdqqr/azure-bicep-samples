# ai-agent-monitoring

- 記事：https://taiyakiman1125.com/archives/7466

ブログ「たいやきまんの技術備忘録」の記事「Application Insights で AI エージェントを監視する」で使った Bicep とスクリプトです。
Foundry のプロンプト エージェントを 2 つ（ツールが動くもの、ツールが壊れたもの）作って呼び、Application Insights の「Agents」とトレースで見え方を確かめます。

## 前提

- Azure CLI（`az login` 済み）。拡張機能は使わず、クエリは `az rest` で呼びます
- Git Bash などの bash、curl、Python 3（JSON の整形に使う）
- 料金：モデルは gpt-4.1-nano（グローバル標準）。記事の検証では 8 回の呼び出しで約 1 円でした

## 手順

| 順 | 実行するもの | 内容 |
| --- | --- | --- |
| 1 | `az group create -n rg-aim-demo -l japaneast` → `az deployment group create -g rg-aim-demo -f main.bicep -p principalId=$(az ad signed-in-user show --query id -o tsv)` | Foundry、プロジェクト proj-aim、gpt-4.1-nano のデプロイ、Log Analytics（law-aim）、Application Insights（appi-aim）、自分への Foundry User ロールを作る |
| 2 | Foundry ポータル：プロジェクト ⇒ トレース ⇒ 接続する | appi-aim を選び、認証の種類は「プロジェクト マネージド ID」で接続する（プロジェクトの ID に監視メトリック発行者ロールが付く） |
| 3 | `export ENDPOINT=<出力の projectEndpoint>` → `bash agents.sh` | プロンプト エージェント aim-learn（Microsoft Learn の MCP サーバー）と aim-broken（存在しないホストの MCP サーバー）を作る |
| 4 | `bash ask.sh aim-learn "Application Insights のサンプリングとは？"` などを数回、`bash ask.sh aim-broken "…"` を数回 | 状態・所要時間・トークン数を表示する。aim-broken は HTTP 400（tool_user_error） |
| 5 | 3〜5 分待って、ポータル：appi-aim ⇒ 調査 ⇒ Agents | エージェント別の呼び出し・エラー・ツール・モデル・トークン。View traces から 1 件ずつ開ける |
| 6 | `bash q.sh '<KQL>'`（queries.kql の各クエリを 1 行にして渡す） | スパンの一覧、失敗とエラーの種類、トークン数、本文が入ったテーブル、課金サイズ |

## 片付け

```bash
TOKEN=$(az account get-access-token --resource https://ai.azure.com --query accessToken -o tsv)
for a in aim-learn aim-broken; do curl -X DELETE "$ENDPOINT/agents/$a?api-version=v1" -H "Authorization: Bearer $TOKEN"; done
az group delete -n rg-aim-demo --yes
az cognitiveservices account purge -l japaneast -g rg-aim-demo -n <Foundry の名前>
```

Foundry は削除後 48 時間、論理削除で残るので purge します。
エージェントを作ると Entra にエージェント ID とブループリントが作られました（記事の検証では、エージェントの削除だけでは残り、RG の削除と purge の後には消えていました）。
