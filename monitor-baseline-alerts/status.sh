#!/usr/bin/env bash
# 修復タスクの状態と、作られたアラート ルールを表示する
export MSYS_NO_PATHCONV=1
source .state
az policy remediation list -g $RG --query "[].[name,provisioningState,deploymentStatus.totalDeployments,deploymentStatus.successfulDeployments,deploymentStatus.failedDeployments,createdOn,lastUpdatedOn]" -o tsv
az resource list -g $RG --query "[?contains(type,'lerts')].[type,name,createdTime]" -o tsv
