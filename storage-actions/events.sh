#!/usr/bin/env bash
# キューに届いたイベントを表示する（Base64 をデコード）
RG=${RG:-rg-sa-demo}
KEY=$(az storage account keys list -g "$RG" -n "$SA" --query "[0].value" -o tsv)
az storage message peek -q sa-events --account-name "$SA" --account-key "$KEY" --num-messages 32 -o json |
  python3 -c 'import json,sys,base64
for m in json.load(sys.stdin):
    e=json.loads(base64.b64decode(m["content"]))
    print(e["eventTime"], e["eventType"], json.dumps(e["data"], ensure_ascii=False))'
