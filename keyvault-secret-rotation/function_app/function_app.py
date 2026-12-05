"""Key Vault の SecretNearExpiry を受けて、ストレージ アカウントのアクセス キーを交互に再生成する（2 セットの資格情報のパターン）。

シークレットのタグ（公式チュートリアルと同じ名前）
  CredentialId       今の値が key1 / key2 のどちらか
  ProviderAddress    ストレージ アカウントのリソース ID
  ValidityPeriodDays 新しいバージョンの有効期間（日）
シークレットの値はログに出さない。
"""
import logging
from datetime import datetime, timedelta, timezone

import azure.functions as func
from azure.identity import DefaultAzureCredential
from azure.keyvault.secrets import SecretClient
from azure.mgmt.storage import StorageManagementClient
from azure.mgmt.storage.models import StorageAccountRegenerateKeyParameters

app = func.FunctionApp()
cred = DefaultAzureCredential()


@app.event_grid_trigger(arg_name="event")
def AKVStorageRotation(event: func.EventGridEvent):
    data = event.get_json()
    logging.info("event type=%s subject=%s version=%s eventTime=%s",
                 event.event_type, event.subject, data.get("Version"), event.event_time)

    # 想定した種類とキー コンテナーのイベントだけ扱う（公式の推奨：トピックと eventType を確かめる）
    if event.event_type != "Microsoft.KeyVault.SecretNearExpiry" or "/Microsoft.KeyVault/vaults/" not in event.topic:
        logging.warning("skip: unexpected event")
        return

    vault, name, version = data["VaultName"], data["ObjectName"], data["Version"]
    client = SecretClient(f"https://{vault}.vault.azure.net", cred)
    current = client.get_secret(name)
    tags = current.properties.tags or {}

    # 再試行や重複でもう新しいバージョンがあるときは、二重に回さない
    if current.properties.version != version:
        logging.info("skip: already rotated (current=%s)", current.properties.version)
        return
    if not {"CredentialId", "ProviderAddress", "ValidityPeriodDays"} <= tags.keys():
        logging.info("skip: no rotation tags on %s", name)
        return

    # /subscriptions/<sub>/resourceGroups/<rg>/providers/Microsoft.Storage/storageAccounts/<name>
    p = tags["ProviderAddress"].split("/")
    sub, rg, account = p[2], p[4], p[8]
    alt = "key2" if tags["CredentialId"] == "key1" else "key1"

    # 今の値ではない方のキーを再生成する（今の値を使っているアプリは、次のローテーションまで動き続ける）
    storage = StorageManagementClient(cred, sub)
    # azure-mgmt-storage 25 では、引数を dict {"key_name": ...} で渡すとキー名が空で送られ（StorageAccountKeyNameNotValid）、
    # 結果の .keys は Mapping の keys() メソッドになる → 引数はモデルで渡し、結果は ["keys"] で取る
    res = storage.storage_accounts.regenerate_key(rg, account, StorageAccountRegenerateKeyParameters(key_name=alt))
    keys = res["keys"]
    new_value = next(k.value for k in keys if k.key_name == alt)

    expires = datetime.now(timezone.utc) + timedelta(days=int(tags["ValidityPeriodDays"]))
    new_tags = dict(tags, CredentialId=alt)
    new = client.set_secret(name, new_value, tags=new_tags, expires_on=expires)
    logging.info("rotated %s: %s -> %s, new version=%s, expires=%s",
                 name, tags["CredentialId"], alt, new.properties.version, expires.isoformat())
