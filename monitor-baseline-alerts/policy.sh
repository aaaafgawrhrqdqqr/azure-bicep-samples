#!/usr/bin/env bash
# ② AMBA の Storage と Key Management のポリシー定義・イニシアティブをサブスクリプションに作り、
#    リソース グループのスコープに割り当てる（システム割り当てマネージド ID ＋ 定義の roleDefinitionIds と同じ「監視ポリシー共同作成者」）
set -euo pipefail
export MSYS_NO_PATHCONV=1
source .state
SUB=$(az account show --query id -o tsv)
RGID=/subscriptions/$SUB/resourceGroups/$RG
for f in out/def-*.json; do
  name=$(python -c "import json,sys;print(json.load(open(sys.argv[1],encoding='utf-8'))['name'])" "$f")
  python -c "
import json,sys;p=json.load(open(sys.argv[1],encoding='utf-8'))['properties']
json.dump(p['policyRule'],open('rule.tmp','w'));json.dump(p['parameters'],open('params.tmp','w'))
json.dump(p['metadata'],open('meta.tmp','w'));open('dn.tmp','w',encoding='utf-8').write(p['displayName'])" "$f"
  az policy definition create -n "$name" --display-name "$(cat dn.tmp)" --mode All \
    --rules rule.tmp --params params.tmp --metadata @meta.tmp --query name -o tsv
done
for f in out/set-*.json; do
  name=$(python -c "import json,sys;print(json.load(open(sys.argv[1],encoding='utf-8'))['name'])" "$f")
  python -c "
import json,sys;p=json.load(open(sys.argv[1],encoding='utf-8'))['properties']
for r in p['policyDefinitions']: r['policyDefinitionId']='/subscriptions/$SUB/providers/Microsoft.Authorization/policyDefinitions/'+r['policyDefinitionId']
json.dump(p['policyDefinitions'],open('defs.tmp','w'));json.dump(p['parameters'],open('params.tmp','w'))
open('dn.tmp','w',encoding='utf-8').write(p['displayName'])" "$f"
  az policy set-definition create -n "$name" --display-name "$(cat dn.tmp)" \
    --definitions defs.tmp --params params.tmp --query name -o tsv
done
rm -f *.tmp
# 割り当て。アクティビティ ログ アラートの置き場所は、既定の rg-amba-monitoring-001（centralus）ではなく rg-ab-demo にする
COMMON='"ALZMonitorResourceGroupName":{"value":"'$RG'"},"ALZMonitorResourceGroupLocation":{"value":"japaneast"}'
az policy assignment create -n amba-storage --display-name "AMBA Storage (rg-ab-demo)" --scope $RGID \
  --policy-set-definition /subscriptions/$SUB/providers/Microsoft.Authorization/policySetDefinitions/Alerting-Storage \
  --params "{$COMMON}" --location japaneast --mi-system-assigned \
  --role 47be4a87-7950-4631-9daf-b664a405f074 --identity-scope $RGID --query name -o tsv
# Key Vault のメトリック アラートは既定で disabled。可用性だけ deployIfNotExists にする
az policy assignment create -n amba-keymgmt --display-name "AMBA Key Management (rg-ab-demo)" --scope $RGID \
  --policy-set-definition /subscriptions/$SUB/providers/Microsoft.Authorization/policySetDefinitions/Alerting-KeyManagement \
  --params "{$COMMON,\"KvAvailabilityPolicyEffect\":{\"value\":\"deployIfNotExists\"}}" --location japaneast --mi-system-assigned \
  --role 47be4a87-7950-4631-9daf-b664a405f074 --identity-scope $RGID --query name -o tsv
date -u +%FT%TZ | tee assigned.log
