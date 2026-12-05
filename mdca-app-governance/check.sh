#!/usr/bin/env bash
# 作ったアプリの権限と同意を Graph で確かめる（ID は表示しない）
set -euo pipefail
az() { command az "$@" | tr -d '\r'; }  # Windows の az は行末に CR を付けるので除く
cd "$(dirname "$0")"; . ./env.sh; . "./$STATE"
for SP in "$HIGH_SP" "$LOW_SP"; do
  az rest --method get --url "$G/servicePrincipals/$SP?\$select=displayName,createdDateTime,passwordCredentials,keyCredentials" \
    --query "{name:displayName,created:createdDateTime,secrets:length(passwordCredentials),certs:length(keyCredentials)}" -o tsv
  az rest --method get --url "$G/servicePrincipals/$SP/appRoleAssignments" \
    --query "value[].{type:'Application',resource:resourceDisplayName}" -o tsv
  az rest --method get --url "$G/oauth2PermissionGrants?\$filter=clientId eq '$SP'" \
    --query "value[].{type:'Delegated',scope:scope,consent:consentType}" -o tsv
done
