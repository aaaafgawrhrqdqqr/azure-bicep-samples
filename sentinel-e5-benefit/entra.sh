#!/usr/bin/env bash
# ③ Entra ID の診断設定で、サインイン ログと監査ログをワークスペースへ送る（テナント単位の設定）
#    要：グローバル管理者かセキュリティ管理者。止めるときは ./entra.sh delete
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
NAME=${DIAG:-se-to-law}
URL="https://management.azure.com/providers/microsoft.aadiam/diagnosticSettings/$NAME?api-version=2017-04-01"
if [ "${1:-}" = delete ]; then az rest --method delete --url "$URL"; echo "削除した"; exit; fi
LOGS=""
for c in SignInLogs AuditLogs NonInteractiveUserSignInLogs ServicePrincipalSignInLogs ManagedIdentitySignInLogs; do
  LOGS="$LOGS{\"category\":\"$c\",\"enabled\":true},"
done
az rest --method put --url "$URL" \
  --body "{\"properties\":{\"workspaceId\":\"$WSID\",\"logs\":[${LOGS%,}]}}" \
  --query "properties.logs[].category" -o tsv
echo "設定した時刻（UTC）: $(date -u +%FT%TZ)"
