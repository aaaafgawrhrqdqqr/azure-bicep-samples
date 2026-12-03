# ③ 元の AppBasic_CL を、集計ルールの最初のビンと同じ時間帯で Level ごとに数える（Basic なので /search を使う）
# $WS はワークスペースの customerId（qs.sh の 1 行目と同じ）。datetime(...) の 2 つは自分のビンの開始・終了時刻（UTC）に置き換える
az rest --method post --url "https://api.loganalytics.io/v1/workspaces/$WS/search?timespan=P1D" --resource https://api.loganalytics.io --body "{\"query\":\"AppBasic_CL | where TimeGenerated >= datetime(2026-12-02T14:00:00Z) and TimeGenerated < datetime(2026-12-02T14:20:00Z) | summarize Count=count() by Level\"}" --query "tables[0].rows" -o tsv
