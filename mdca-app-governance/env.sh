# 共通の設定（各スクリプトの先頭で読み込む）
export MSYS_NO_PATHCONV=1            # Git Bash で /v1.0/... がパスに変換されないように
G=https://graph.microsoft.com/v1.0
GRAPH_APPID=00000003-0000-0000-c000-000000000000   # Microsoft Graph のアプリ ID（全テナント共通）
HIGH_NAME=${HIGH_NAME:-ag-demo-high}   # 高い権限（アプリケーションの許可）を付けるテスト用アプリ
LOW_NAME=${LOW_NAME:-ag-demo-low}      # 低い権限（委任の User.Read）だけのテスト用アプリ
HIGH_PERM=${HIGH_PERM:-Mail.ReadWrite} # 高い権限の例（書き込みのアプリケーションの許可）
STATE=.state
graph_sp() { az rest --method get --url "$G/servicePrincipals(appId='$GRAPH_APPID')?\$select=id" --query id -o tsv; }
