#!/usr/bin/env bash
# テスト用のアプリ登録を 2 つ作る（シークレット・証明書は作らない＝トークンは取れない）
#  ag-demo-high：Graph の Mail.ReadWrite（アプリケーションの許可）＋管理者の同意
#  ag-demo-low ：Graph の User.Read（委任）＋管理者の同意（組織全体）
set -euo pipefail
az() { command az "$@" | tr -d '\r'; }  # Windows の az は行末に CR を付けるので除く
cd "$(dirname "$0")"; . ./env.sh
GSP=$(graph_sp)
GRAPH_APPID=$(az rest --method get --url "$G/servicePrincipals/$GSP?\$select=appId" --query appId -o tsv)
ROLE_ID=$(az rest --method get --url "$G/servicePrincipals/$GSP?\$select=appRoles" \
  --query "appRoles[?value=='$HIGH_PERM'].id | [0]" -o tsv)
SCOPE_ID=$(az rest --method get --url "$G/servicePrincipals/$GSP?\$select=oauth2PermissionScopes" \
  --query "oauth2PermissionScopes[?value=='User.Read'].id | [0]" -o tsv)

new_app() {  # $1=表示名 $2=requiredResourceAccess の JSON
  az rest --method post --url "$G/applications" --headers Content-Type=application/json \
    --body "{\"displayName\":\"$1\",\"signInAudience\":\"AzureADMyOrg\",\"requiredResourceAccess\":[$2]}" \
    --query "join(' ', [id, appId])" -o tsv
}
new_sp() { az rest --method post --url "$G/servicePrincipals" --headers Content-Type=application/json \
  --body "{\"appId\":\"$1\"}" --query id -o tsv; }

# ① 高い権限のアプリ
read -r HIGH_OBJ HIGH_APPID < <(new_app "$HIGH_NAME" "{\"resourceAppId\":\"$GRAPH_APPID\",\"resourceAccess\":[{\"id\":\"$ROLE_ID\",\"type\":\"Role\"}]}")
HIGH_SP=$(new_sp "$HIGH_APPID")
# 管理者の同意（アプリケーションの許可）＝ Graph のサービス プリンシパルにアプリ ロールの割り当てを作る
az rest --method post --url "$G/servicePrincipals/$GSP/appRoleAssignedTo" --headers Content-Type=application/json \
  --body "{\"principalId\":\"$HIGH_SP\",\"resourceId\":\"$GSP\",\"appRoleId\":\"$ROLE_ID\"}" \
  --query "{permission:'$HIGH_PERM',created:createdDateTime}" -o tsv

# ② 低い権限のアプリ
read -r LOW_OBJ LOW_APPID < <(new_app "$LOW_NAME" "{\"resourceAppId\":\"$GRAPH_APPID\",\"resourceAccess\":[{\"id\":\"$SCOPE_ID\",\"type\":\"Scope\"}]}")
LOW_SP=$(new_sp "$LOW_APPID")
# 管理者の同意（委任の許可、組織全体）＝ oauth2PermissionGrant を AllPrincipals で作る
az rest --method post --url "$G/oauth2PermissionGrants" --headers Content-Type=application/json \
  --body "{\"clientId\":\"$LOW_SP\",\"consentType\":\"AllPrincipals\",\"resourceId\":\"$GSP\",\"scope\":\"User.Read\"}" \
  --query "{permission:scope,consent:consentType}" -o tsv

printf 'HIGH_OBJ=%s\nLOW_OBJ=%s\nHIGH_SP=%s\nLOW_SP=%s\n' "$HIGH_OBJ" "$LOW_OBJ" "$HIGH_SP" "$LOW_SP" > "$STATE"
echo "作成した時刻（UTC）: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
