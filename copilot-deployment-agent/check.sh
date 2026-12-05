#!/usr/bin/env bash
# 生成された IaC と直した IaC を、作る前に確かめる・作る・消すためのコマンド
set -euo pipefail
LOC=${LOC:-japaneast}
RG=${RG:-rg-dp-demo}
here=$(cd "$(dirname "$0")" && pwd)
# 組み込みロールの定義 ID は名前から引く
role_id() { az role definition list --name "Storage Blob Data Contributor" --query "[0].name" -o tsv; }

case "${1:-}" in
  lint)       # Bicep の文法チェック（生成版も警告は出なかった）
    az bicep lint --file "$here/generated/bicep/main.bicep"
    az bicep lint --file "$here/fixed/bicep/main.bicep" ;;
  validate)   # デプロイ前の検証。App Service のクォータが 0 だと SubscriptionIsOverQuotaForSku で止まる
    az deployment sub validate -l "$LOC" -n dp-validate -f "$here/fixed/bicep/main.bicep" -p skuName="${SKU:-F1}" blobDataContributorRoleId="$(role_id)" ;;
  whatif)
    az deployment sub what-if -l "$LOC" -n dp-whatif -f "$here/fixed/bicep/main.bicep" -p blobDataContributorRoleId="$(role_id)" ;;
  tf-apply)   # 直した Terraform（既存の RG が要る）。公開鍵のパスは SSH_PUB で渡す
    az group create -n "$RG" -l "$LOC" -o none
    cd "$here/fixed/terraform"
    terraform init -input=false
    terraform apply -auto-approve -var "resource_group_name=$RG" -var "ssh_public_key=$(cat "${SSH_PUB:?SSH_PUB に公開鍵のパス}")"
    az network nic list-effective-nsg -g "$RG" -n nic-dp-demo \
      --query "value[0].effectiveSecurityRules[?direction=='Inbound'].{name:name,priority:priority,access:access}" -o table ;;
  cleanup)
    (cd "$here/fixed/terraform" && terraform destroy -auto-approve -var "resource_group_name=$RG" -var "ssh_public_key=$(cat "${SSH_PUB:?}")") || true
    az group delete -n "$RG" --yes ;;
  *) echo "usage: $0 lint|validate|whatif|tf-apply|cleanup"; exit 1 ;;
esac
