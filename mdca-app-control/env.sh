# 共通の設定。各スクリプトの先頭で読み込む
export MSYS_NO_PATHCONV=1
: "${TARGET_UPN:?TARGET_UPN（対象ユーザーの UPN）を設定してください}"
POLICY_NAME="${POLICY_NAME:-BLOG-cs session control}"
SPO_APP_ID=00000003-0000-0ff1-ce00-000000000000   # Office 365 SharePoint Online（OneDrive もこのアプリ） allow-guid
GRAPH=https://graph.microsoft.com/v1.0
