#!/usr/bin/env bash
# 対象ユーザーの SharePoint Online（OneDrive を含む）へのサインインと、条件付きアクセスの結果を見る
# 非対話のサインインも含めるため beta の API を使う（反映は数分遅れ）。引数：何分前から（既定 30）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
SINCE=$(date -u -d "-${1:-30} min" +%FT%TZ)
az rest --method get \
  --url "https://graph.microsoft.com/beta/auditLogs/signIns?\$filter=userPrincipalName eq '$TARGET_UPN' and createdDateTime ge $SINCE and appId eq '$SPO_APP_ID' and (signInEventTypes/any(t: t eq 'interactiveUser') or signInEventTypes/any(t: t eq 'nonInteractiveUser'))&\$top=20" \
  --query "value[].{time:createdDateTime,app:appDisplayName,interactive:isInteractive,client:clientAppUsed,ca:conditionalAccessStatus,error:status.errorCode}" -o table
