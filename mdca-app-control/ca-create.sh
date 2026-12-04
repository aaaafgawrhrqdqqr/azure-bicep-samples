#!/usr/bin/env bash
# 対象ユーザー 1 人だけ、ブラウザーでの SharePoint Online（OneDrive を含む）を
# 「アプリの条件付きアクセス制御を使う（カスタム ポリシー）」で Defender for Cloud Apps に回す
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
OID=$(az rest --method get --url "$GRAPH/users/$TARGET_UPN" --query id -o tsv)
cat > policy.json <<JSON
{
  "displayName": "$POLICY_NAME",
  "state": "enabled",
  "conditions": {
    "users": { "includeUsers": ["$OID"] },
    "applications": { "includeApplications": ["$SPO_APP_ID"] },
    "clientAppTypes": ["browser"]
  },
  "grantControls": { "operator": "OR", "builtInControls": ["mfa"] },
  "sessionControls": {
    "cloudAppSecurity": { "isEnabled": true, "cloudAppSecurityType": "mcasConfigured" }
  }
}
JSON
ID=$(az rest --method post --url "$GRAPH/identity/conditionalAccess/policies" \
  --headers "Content-Type=application/json" --body @policy.json --query id -o tsv)
echo "$ID" > .state
echo "作成した時刻（UTC）: $(date -u +%FT%TZ)"
az rest --method get --url "$GRAPH/identity/conditionalAccess/policies/$ID" \
  --query "{name:displayName,state:state,session:sessionControls.cloudAppSecurity.cloudAppSecurityType}" -o table
