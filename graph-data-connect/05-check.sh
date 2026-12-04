#!/usr/bin/env bash
# ⑤ 実行結果（コピーした件数・時間・DIU）と、出力ファイルの数・行数・列名を表示する（中身は表示しない）
set -euo pipefail
cd "$(dirname "$0")"; . ./env.sh
NOW=$(date -u +%FT%TZ); FROM=$(date -u -d '-1 day' +%FT%TZ)
az rest --method post --url "$(adf /pipelineruns/$RUN/queryActivityruns)" \
  --body "{\"lastUpdatedAfter\":\"$FROM\",\"lastUpdatedBefore\":\"$NOW\"}" \
  --query "value[].{status:status,min:to_string(durationInMs),read:output.rowsRead,copied:output.rowsCopied,diu:output.usedDataIntegrationUnits,err:error.message}" -o yaml
az storage blob list --account-name "$STG" -c mgdc --prefix message/ --auth-mode login --query "[].{name:name,bytes:properties.contentLength}" -o table
TMP=$(mktemp -d); W=$(cygpath -w "$TMP" 2>/dev/null || echo "$TMP")   # Windows の az には Windows のパスを渡す
az storage blob download-batch --account-name "$STG" -s mgdc --pattern 'message/*' -d "$W" --auth-mode login --only-show-errors -o none 2>/dev/null
python -X utf8 - "$W" <<'PY'
import json, os, sys
rows, files_n, cols = 0, 0, set()
for root, _, files in os.walk(sys.argv[1]):
    if 'metadata' in root: continue          # JobMetadata・UserMetadata は数えない
    for f in files:
        files_n += 1
        for line in open(os.path.join(root, f), encoding='utf-8-sig'):
            if line.strip():
                rows += 1; cols |= set(json.loads(line).keys())
print(f"データのファイル: {files_n} 個、行数: {rows}"); print("列: " + ", ".join(sorted(cols)))
PY
rm -rf "$TMP"
