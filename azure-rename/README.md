# Azureのリソース名は変更できるか（検証用）

記事：https://taiyakiman1125.com/ （「Azureのリソース名は変更できるか」）

## 手順
1. `create.ps1` … rg-rename-demo（東日本）に NSG・VNet・NIC・VM（Ubuntu 22.04、Standard_B1s）を作る。OSディスクとNICの削除オプションは Detach。
2. `tries.sh` … `--set name` での書き換え、OSの中のホスト名の変更、VMの作り直し、別のリソースグループへの移動を順に試す。

## 片付け
```bash
az group delete -n rg-rename-demo --yes
az group delete -n rg-rename2-demo --yes
```

## 費用の目安
B1s は東日本で1時間2.16円（2026年12月の小売価格）。30分ほどで消せば数円。
