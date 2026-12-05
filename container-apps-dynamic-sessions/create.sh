#!/bin/bash
# 東日本に Python のコード インタープリターのセッション プールを作る
set -e
RG=${RG:-rg-dyn-demo}; POOL=${POOL:-dyn-pool}
az extension add --name containerapp --upgrade --allow-preview true -y
az group create -n $RG -l japaneast -o none
# 最大同時セッション数は 5〜600（1 にすると SessionPoolInvalidMaxConcurrentSessions）
az containerapp sessionpool create -n $POOL -g $RG -l japaneast \
  --container-type PythonLTS --max-sessions 5 --cooldown-period 300 \
  --network-status EgressDisabled -o none
# CLI で作った人には Session Executor が自動で付く。ほかの ID には次のように付ける
# az role assignment create --role "Azure ContainerApps Session Executor" --assignee <ID> \
#   --scope $(az containerapp sessionpool show -n $POOL -g $RG --query id -o tsv)
echo "export POOL_EP=$(az containerapp sessionpool show -n $POOL -g $RG --query properties.poolManagementEndpoint -o tsv)"
