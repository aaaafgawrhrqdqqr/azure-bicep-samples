# ロジック アプリ（従量課金）の定義を作って標準出力に出す。
# 共通アラート スキーマを受け取り、アダプティブ カードに組み立てて、Teams のワークフローの Webhook に POST する。
# Webhook の URL はワークフローのパラメーター teamsUrl（securestring）で渡す。空なら POST しない（カードの確認だけ）。
# 使い方: python make-workflow.py <location>   ※ TEAMS_WEBHOOK_URL 環境変数があればその値を入れる
import json, os, sys

loc = sys.argv[1]
url = os.environ.get('TEAMS_WEBHOOK_URL', '')
E = "triggerBody()?['data']?['essentials']"
M = "triggerBody()?['data']?['alertContext']?['condition']?['allOf']?[0]"

card = {
    "$schema": "http://adaptivecards.io/schemas/adaptive-card.json",
    "type": "AdaptiveCard",
    "version": "1.4",
    "msteams": {"width": "Full"},
    "body": [
        {"type": "TextBlock", "size": "Large", "weight": "Bolder", "wrap": True,
         "color": f"@{{if(equals({E}?['monitorCondition'], 'Fired'), 'Attention', 'Good')}}",
         "text": f"@{{if(equals({E}?['monitorCondition'], 'Fired'), '【発火】', '【解決】')}} @{{{E}?['alertRule']}}"},
        {"type": "FactSet", "facts": [
            {"title": "状態", "value": f"@{{{E}?['monitorCondition']}}"},
            {"title": "重大度", "value": f"@{{{E}?['severity']}}"},
            {"title": "対象", "value": f"@{{last(split({E}?['alertTargetIDs']?[0], '/'))}}"},
            {"title": "条件", "value": f"@{{{M}?['metricName']}} @{{{M}?['operator']}} @{{{M}?['threshold']}}（@{{{E}?['monitoringService']}}）"},
            {"title": "値", "value": f"@{{{M}?['metricValue']}}"},
            {"title": "時刻（日本）", "value": f"@{{convertTimeZone(coalesce({E}?['resolvedDateTime'], {E}?['firedDateTime']), 'UTC', 'Tokyo Standard Time', 'yyyy/MM/dd HH:mm:ss')}}"},
        ]},
    ],
    "actions": [
        {"type": "Action.OpenUrl", "title": "リソースをポータルで開く",
         "url": f"@{{concat('https://portal.azure.com/#resource', {E}?['alertTargetIDs']?[0])}}"}
    ],
}

definition = {
    "$schema": "https://schema.management.azure.com/providers/Microsoft.Logic/schemas/2016-06-01/workflowdefinition.json#",
    "contentVersion": "1.0.0.0",
    "parameters": {"teamsUrl": {"type": "securestring", "defaultValue": ""}},
    "triggers": {"manual": {"type": "Request", "kind": "Http", "inputs": {"schema": {}}}},
    "actions": {
        "Card": {"type": "Compose", "runAfter": {}, "inputs": card},
        "IfUrl": {
            "type": "If", "runAfter": {"Card": ["Succeeded"]},
            "expression": {"and": [{"not": {"equals": ["@parameters('teamsUrl')", ""]}}]},
            "actions": {
                "PostToTeams": {
                    "type": "Http", "runAfter": {},
                    "inputs": {
                        "method": "POST", "uri": "@parameters('teamsUrl')",
                        "headers": {"Content-Type": "application/json"},
                        "body": {"type": "message", "attachments": [
                            {"contentType": "application/vnd.microsoft.card.adaptive", "contentUrl": None,
                             "content": "@outputs('Card')"}]},
                    },
                    # 実行履歴に Webhook の URL を残さない
                    "runtimeConfiguration": {"secureData": {"properties": ["inputs"]}},
                }
            },
            "else": {"actions": {}},
        },
    },
    "outputs": {},
}

body = {"location": loc, "properties": {"state": "Enabled", "definition": definition,
        "parameters": {"teamsUrl": {"value": url}}}}
# 日本語は \u でエスケープする（Windows の az で文字化けしないように）
print(json.dumps(body, ensure_ascii=True))
