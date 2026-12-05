# 共通の設定（各スクリプトの先頭で読み込む）
export MSYS_NO_PATHCONV=1            # Git Bash で /v1.0/... がパスに変換されないように
G=https://graph.microsoft.com/v1.0
HIGH_NAME=${HIGH_NAME:-ag-demo-high}   # 高い権限（アプリケーションの許可）を付けるテスト用アプリ
LOW_NAME=${LOW_NAME:-ag-demo-low}      # 低い権限（委任の User.Read）だけのテスト用アプリ
HIGH_PERM=${HIGH_PERM:-Mail.ReadWrite} # 高い権限の例（書き込みのアプリケーションの許可）
STATE=.state
# Microsoft Graph のサービス プリンシパル（servicePrincipalNames で探す）
graph_sp() { az rest --method get --url "$G/servicePrincipals?\$filter=servicePrincipalNames/any(n:n eq 'https://graph.microsoft.com')&\$select=id" --query "value[0].id" -o tsv; }
