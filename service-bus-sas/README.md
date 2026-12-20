# service-bus-sas

ブログ「たいやきまんの技術備忘録」の記事「Service BusのSASとは」で使ったBicepとスクリプトです。

## 前提

- Azure CLI（`az login` 済み）、Python 3.9以降
- `pip install azure-servicebus azure-identity`

## 手順

```bash
az group create -n rg-sbsas-demo -l japaneast
az deployment group create -g rg-sbsas-demo -f main.bicep --query properties.outputs.namespaceName.value -o tsv
NS=<出力された名前>
python sas_test.py rg-sbsas-demo $NS sas      # 権限・期限・キー違い
python http_test.py rg-sbsas-demo $NS         # HTTPSの応答、期限切れの許容

# キューのロールを自分に付ける（受信は Azure Service Bus Data Receiver）
SCOPE=$(az servicebus queue show -g rg-sbsas-demo --namespace-name $NS -n orders --query id -o tsv)
az role assignment create --assignee $(az ad signed-in-user show --query id -o tsv) \
  --role "Azure Service Bus Data Sender" --scope "$SCOPE"
python entra_stable.py rg-sbsas-demo $NS      # o が並ぶまで何度か実行する
python disable_test.py rg-sbsas-demo $NS      # ローカル認証を無効にする

az group delete -n rg-sbsas-demo --yes
```

## 注意

- Git Bashでは、ロールのコマンドの前に `export MSYS_NO_PATHCONV=1` を実行する（`/subscriptions` がパスに変換されるため）。
- キーと接続文字列は画面に出しません。
