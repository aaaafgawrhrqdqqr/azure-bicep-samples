#!/usr/bin/env bash
# ① Azure 側（Defender for Cloud）で読めるものを数える：CSPM のプラン、セキュア スコア、推奨事項、攻撃パス
#    読み取りだけ。権限はサブスクリプションの閲覧者（またはセキュリティ閲覧者）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
echo "== CSPM のプラン（CloudPosture が Free なら Defender CSPM は無効、FoundationalCspm は無料の基本）"
az security pricing list --query "value[?name=='CloudPosture' || name=='FoundationalCspm'].{plan:name,tier:pricingTier}" -o table
echo "== securityresources の種類ごとの件数"
arg "securityresources | summarize n=count() by resourceType=type | order by n desc"
echo "== セキュア スコア（Azure ポータルの従来のスコア）"
arg "securityresources | where type == 'microsoft.security/securescores' | project current=properties.score.current, max=properties.score.max, percentage=properties.score.percentage"
echo "== 推奨事項（評価）の状態"
arg "securityresources | where type == 'microsoft.security/assessments' | summarize n=count() by status=tostring(properties.status.code)"
echo "== 攻撃パス（Defender CSPM が必要）"
arg "securityresources | where type =~ 'microsoft.security/attackpaths' | count"
