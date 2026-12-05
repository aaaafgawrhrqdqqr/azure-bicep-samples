#!/usr/bin/env bash
# ② 関数のコードを zip にしてデプロイ（Flex 従量課金は requirements.txt をリモート ビルドで入れる）し、
#    Key Vault のシステム トピックと SecretNearExpiry のイベント サブスクリプションを作る
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
rm -f func.zip
(cd function_app && python -c "import zipfile,os;z=zipfile.ZipFile('../func.zip','w',zipfile.ZIP_DEFLATED);[z.write(f) for f in os.listdir('.') if os.path.isfile(f)];z.close()")
az functionapp deployment source config-zip -n "$FUNC" -g "$RG" --src func.zip --build-remote true --query provisioningState -o tsv 2>/dev/null || true
az functionapp function list -n "$FUNC" -g "$RG" --query "[].name" -o tsv

KV_ID=$(az keyvault show -n "$KV" --query id -o tsv)
FUNC_ID=$(az functionapp show -n "$FUNC" -g "$RG" --query id -o tsv)
az eventgrid system-topic create -n "evgt-$KV" -g "$RG" -l "$LOC" --topic-type Microsoft.KeyVault.vaults --source "$KV_ID" --query provisioningState -o tsv
az eventgrid system-topic event-subscription create -n secret-near-expiry -g "$RG" --system-topic-name "evgt-$KV" \
  --endpoint-type azurefunction --endpoint "$FUNC_ID/functions/$FUNC_NAME" \
  --included-event-types Microsoft.KeyVault.SecretNearExpiry \
  --query provisioningState -o tsv
