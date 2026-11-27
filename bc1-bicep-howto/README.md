# bc1-bicep-howto

ブログ「たいやきまんの技術備忘録」の「Bicep の書き方」で使った Bicep です。構文（param、var、resource、子リソース、ループ、条件、existing、module、output、type、func、import）とファイル構成の例です。

## ファイル

| ファイル | 内容 |
|---|---|
| `main.bicep` | 入口。パラメーター、変数、モジュールの呼び出し、出力 |
| `modules/storage.bicep` | ストレージ アカウントと、ループで作る Blob コンテナー（入れ子の子リソースと parent） |
| `modules/network.bicep` | 仮想ネットワーク。サブネットはプロパティの中のループ |
| `shared/types.bicep` | `@export()` した型（environmentType、containerType）と関数（resourceName） |
| `main.dev.bicepparam` | dev 環境の値（仮想ネットワークあり、コンテナー 2 つ） |
| `main.prod.bicepparam` | prod 環境の値（仮想ネットワークなし、ZRS） |
| `bicepconfig.json` | リンターのルール |
| `existing-demo.bicep` | 既存のストレージ アカウントを `existing` で参照してプロパティを出力する |

## 作られるもの（dev）

| リソース | 内容 |
|---|---|
| ストレージ アカウント | `st<appName><env><uniqueString>`、Standard_LRS（prod は Standard_ZRS）、TLS 1.2、Blob の匿名アクセス無効 |
| Blob コンテナー | `data`、`logs` |
| 仮想ネットワーク | `vnet-<appName>-<env>-<5 文字>`、10.20.0.0/16、サブネット 2 つ |

## 確かめる（Azure CLI）

```bash
az bicep lint --file main.bicep
az group create -n rg-bc-demo -l japaneast
az deployment group what-if -g rg-bc-demo --template-file main.bicep --parameters main.dev.bicepparam
az deployment group create -g rg-bc-demo -n howto-dev --template-file main.bicep --parameters main.dev.bicepparam
```

## 片付け

```bash
az group delete -n rg-bc-demo --yes
```
