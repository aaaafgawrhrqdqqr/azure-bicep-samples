#!/usr/bin/env bash
# host.jsonのパターン（hosts/<名前>.json）を app/host.json にしてzipでデプロイする。使い方: bash deploy.sh <名前>
set -e
export MSYS_NO_PATHCONV=1
RG=rg-funchost-demo; APP=${APP:-funchost-demo-0101}; N=$1
cp hosts/$N.json app/host.json
rm -f app.zip; (cd app && python -c "import zipfile,os;z=zipfile.ZipFile('../app.zip','w');[z.write(os.path.join(r,f),os.path.relpath(os.path.join(r,f),'.')) for r,d,fs in os.walk('.') for f in fs];z.close()")
echo "$(date +%T) deploy $N"
az functionapp deployment source config-zip -g $RG -n $APP --src app.zip -o none 2>&1 | grep -v -i warning | tail -2
echo "$(date +%T) deployed"
