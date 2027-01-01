# Functionsのhost.jsonの検証用

記事：https://taiyakiman1125.com/archives/13052

## 手順
1. `create.sh` … rg-funchost-demo（東日本）に Flex 従量課金の関数アプリ（PowerShell 7.4）、ストレージ、Application Insights を作る。
2. `deploy.sh <名前>` … `hosts/<名前>.json` を `app/host.json` にして zip でデプロイする。
   - `base` … 拡張バンドル `[4.0.0, 5.0.0)`
   - `bundle3` … `[3.3.0, 4.0.0)`
   - `bundle9` … ない版 `[9.0.0, 10.0.0)`（ホストが起動しない）
   - `timeout10` … `functionTimeout` を 10 秒
   - `logwarn` … `logging.logLevel.Function` を Warning
3. `call.sh [秒]` … `admin/host/status` でホストの状態とバンドルの版を出し、`/api/hello?sleep=秒` を呼ぶ（キーは画面に出さない）。
4. `aiq.sh <AppId> "<KQL>"` … Application Insights に REST で問い合わせる（traces と requests を見る）。
5. アプリ設定での上書き：
```bash
az functionapp config appsettings set -g rg-funchost-demo -n <アプリ名> --settings AzureFunctionsJobHost__functionTimeout=00:00:10
```

## 片付け
```bash
az group delete -n rg-funchost-demo --yes
```

## 費用の目安
呼び出しが数十回なら、ストレージと Application Insights を含めて数円。
