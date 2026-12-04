#!/usr/bin/env bash
# ② Entra アプリを作り、Key Vault で作った証明書を資格情報にする（シークレットは作らない）
#    ※テナントの変更。実行する人＝アプリの所有者（Exchange Online のメールボックスと E5 のライセンスが必要）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
APP_NAME=${APP_NAME:-gd-demo-app}; CERT=${CERT:-gd-app-cert}

APP_ID=$(az ad app create --display-name "$APP_NAME" --sign-in-audience AzureADMyOrg --query appId -o tsv)
APP_OBJ=$(az ad app show --id "$APP_ID" --query id -o tsv)
az ad sp create --id "$APP_ID" --query displayName -o tsv
az ad app owner add --id "$APP_ID" --owner-object-id "$(az ad signed-in-user show --query id -o tsv)" 2>/dev/null || true

# 証明書は Key Vault の中で作る（秘密鍵は Key Vault から出さない。PFX は Data Factory が Key Vault から読む）
az keyvault certificate create --vault-name "$KV" -n "$CERT" -p "$(az keyvault certificate get-default-policy)" --query status -o tsv
CER=$(az keyvault certificate show --vault-name "$KV" -n "$CERT" --query cer -o tsv)   # 公開鍵の部分だけ
az rest --method patch --url "https://graph.microsoft.com/v1.0/applications/$APP_OBJ" \
  --body "{\"keyCredentials\":[{\"type\":\"AsymmetricX509Cert\",\"usage\":\"Verify\",\"key\":\"$CER\",\"displayName\":\"CN=CLIGetDefaultPolicy\"}]}"
az ad app show --id "$APP_ID" --query "keyCredentials[].{type:type,end:endDateTime}" -o table
# Microsoft 365 のコネクタ用に、同じ PFX（base64）を普通のシークレットにもコピーする（値は表示しない。要 Key Vault Secrets Officer）
( V=$(az keyvault secret show --vault-name "$KV" -n "$CERT" --query value -o tsv | tr -d '
')
  az keyvault secret set --vault-name "$KV" -n "$CERT-b64" --value "$V" --query name -o tsv; unset V )

# アプリに出力先のコンテナーだけ書き込ませる（Microsoft Graph Data Connect の要件：ストレージ BLOB データ共同作成者）
SCOPE="$(az storage account show -g "$RG" -n "$STG" --query id -o tsv)/blobServices/default/containers/mgdc"
az role assignment create --assignee "$APP_ID" --role "Storage Blob Data Contributor" --scope "$SCOPE" --query roleDefinitionName -o tsv

echo "APP_NAME=$APP_NAME" >> "$STATE"; echo "CERT=$CERT" >> "$STATE"
echo "次はポータルで：Microsoft Graph Data Connect にこのアプリを登録 → グローバル管理者（別のアカウント）が承認"
