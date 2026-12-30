# AzureのリソースIDの形式と確かめ方（検証用）

記事：https://taiyakiman1125.com/archives/（公開後に追記）

## 手順
1. `create.sh` … rg-resid-demo（東日本）に NSG（nsg-web）、VNet（vnet-web、サブネット snet-app）、NSG の削除ロック（lock-nsg）を作る。
2. `ids.sh` … RG・NSG・VNet・サブネット・ロックのリソース ID を CLI と Resource Graph で出す（サブスクリプション ID は `<sub>` に置き換えて表示）。
3. `tries.sh` … 全部大文字の ID、サブネットの ID、`resourceGroups` の s が抜けた ID で `az resource show --ids` を試す。
4. `move.sh` … rg-resid2-demo を作り、ロック付きの NSG を移して、新旧の ID とロックの ID を比べる。

## 片付け
ロックが付いたままだと RG を消せないので、先にロックを外す。
```bash
az lock delete -n lock-nsg -g rg-resid2-demo --resource-name nsg-web --resource-type Microsoft.Network/networkSecurityGroups
az group delete -n rg-resid2-demo --yes
az group delete -n rg-resid-demo --yes
```

## 費用の目安
VNet・NSG・ロックは無料。
