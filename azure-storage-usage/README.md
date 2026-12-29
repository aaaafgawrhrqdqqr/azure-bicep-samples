# Azure Storageの使用量の確認方法（検証用）

記事：https://taiyakiman1125.com/archives/13027

## 手順
1. `create.ps1` … rg-stusage-demo（東日本）に Storage アカウント（Standard_LRS、BLOB の論理的な削除 7 日）とコンテナー logs・images を作り、30MB と 13MB のファイルを入れる。`SA_NAME` に Storage アカウント名を入れてから実行する。
2. `az storage blob delete` で images の old-photo.jpg（5MB）を消す（論理的な削除で残る）。
3. `sum.sh` … コンテナーごとの BLOB の数と合計サイズを、削除済みを含む・含まないの両方で出す。
4. `metrics.sh` … コンテナー別の容量メトリックを有効にし、アカウント全体とコンテナー別の容量メトリックを見る。
5. `inventory-policy.json` … BLOB インベントリのルール（毎日、CSV、削除済みを含む）。
   `az storage account blob-inventory-policy create -g rg-stusage-demo --account-name $SA_NAME --policy @inventory-policy.json`

## 片付け
```bash
az group delete -n rg-stusage-demo --yes
```

## 費用の目安
データは 50MB ほどなので、保存の料金は 1 円未満。コンテナー別の容量メトリックとインベントリも、この規模では 1 円未満。
