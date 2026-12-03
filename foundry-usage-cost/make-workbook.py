# ワークブック（Notebook/1.0）の定義を作り、ARM の本文 workbook.json に書く
import json, sys, uuid
law = sys.argv[1]

def q(title, query, viz, size=0, extra=None):
    c = {"version": "KqlItem/1.0", "query": query, "size": size, "title": title,
         "queryType": 0, "resourceType": "microsoft.operationalinsights/workspaces",
         "crossComponentResources": [law], "visualization": viz,
         "timeContextFromParameter": "TimeRange"}
    if extra: c.update(extra)
    return {"type": 3, "content": c, "name": title}

tok = ("FoundryUsage_CL | where MetricName in ('ProcessedPromptTokens','GeneratedTokens')"
       " | summarize Input=sumif(Total, MetricName=='ProcessedPromptTokens'), Output=sumif(Total, MetricName=='GeneratedTokens') by Deployment"
       " | extend EstimatedCostJPY=round(Input/1000000.0*{InputPrice} + Output/1000000.0*{OutputPrice}, 2)"
       " | order by EstimatedCostJPY desc")
trend = ("FoundryUsage_CL | where MetricName in ('ProcessedPromptTokens','GeneratedTokens')"
         " | summarize Tokens=sum(Total) by Deployment, bin(TimeGenerated, 5m)")
thr = ("FoundryUsage_CL | where MetricName == 'AzureOpenAIRequests'"
       " | summarize Requests=sum(Total), Throttled=sumif(Total, StatusCode=='429') by Deployment"
       " | extend ThrottledPercent=round(100.0*Throttled/Requests, 1)")
cmp_ = ("AzureMetrics | where MetricName in ('ProcessedPromptTokens','GeneratedTokens')"
        " | summarize Total=sum(Total) by MetricName")

wb = {"version": "Notebook/1.0", "items": [
    {"type": 1, "content": {"json": "## Foundry の利用量と概算コスト\nデプロイ（チーム）ごとのトークン量、概算コスト、429 の割合"}, "name": "title"},
    {"type": 9, "content": {"version": "KqlParameterItem/1.0", "parameters": [
        {"id": str(uuid.uuid4()), "version": "KqlParameterItem/1.0", "name": "TimeRange", "label": "期間", "type": 4, "isRequired": True,
         "value": {"durationMs": 86400000}, "typeSettings": {"selectableValues": [{"durationMs": 3600000}, {"durationMs": 86400000}, {"durationMs": 2592000000}]}},
        {"id": str(uuid.uuid4()), "version": "KqlParameterItem/1.0", "name": "InputPrice", "label": "入力単価（円/100万トークン）", "type": 1, "value": "71.5927"},
        {"id": str(uuid.uuid4()), "version": "KqlParameterItem/1.0", "name": "OutputPrice", "label": "出力単価（円/100万トークン）", "type": 1, "value": "572.742"}],
        "style": "pills", "queryType": 0, "resourceType": "microsoft.operationalinsights/workspaces"}, "name": "params"},
    q("デプロイ別のトークンと概算コスト", tok, "table"),
    q("デプロイ別のトークンの推移", trend, "timechart"),
    q("デプロイ別の 429（スロットリング）", thr, "table"),
    q("（比較）診断設定の AzureMetrics の合計", cmp_, "table"),
]}
body = {"location": "japaneast", "kind": "shared",
        "properties": {"displayName": "Foundry の利用量と概算コスト", "category": "workbook",
                       "sourceId": law, "serializedData": json.dumps(wb, ensure_ascii=False)}}
json.dump(body, open("workbook.json", "w", encoding="utf-8"), ensure_ascii=False)
print("ok")
