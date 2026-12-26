# Front Doorの配信元のホスト ヘッダー

記事：Front Doorの配信元のホスト ヘッダーとは｜404とリダイレクトの原因（たいやきまんの技術備忘録）

App ServiceをFront Door Standardの配信元にして、配信元のホスト ヘッダーを「App Serviceのホスト名」と「空欄」にしたときに、配信元が受け取るHostと応答を比べる。

## 構成
- App Service（Linux、Node 24、F1）：`app/server.js`。受け取ったHostとX-Forwarded-Hostを返す。パスの末尾が`login`ならHostから、`xlogin`ならX-Forwarded-Hostから絶対URLを作って302を返す。HTTPSのみ・ARRアフィニティを有効にする。
- Front Door Standard：`create-fd.ps1`（az rest）
  - og-apphost：ホスト ヘッダー＝App Serviceのホスト名
  - og-blank：ホスト ヘッダーを指定しない
  - ルート：`/a/*`→og-apphost（HTTPS）、`/b/*`→og-blank（HTTPS）、`/c/*`→og-apphost（配信元へHTTP）

## 手順
```powershell
az group create -n rg-fdhost-demo -l japanwest --tags expires=<日付>
az appservice plan create -n plan-fdhost -g rg-fdhost-demo -l japanwest --sku F1 --is-linux
az webapp create -n <アプリ名> -g rg-fdhost-demo -p plan-fdhost --runtime NODE:24-lts
az webapp config set -n <アプリ名> -g rg-fdhost-demo --startup-file "node server.js"
Compress-Archive -Path app\server.js,app\package.json -DestinationPath app.zip
az webapp deploy -n <アプリ名> -g rg-fdhost-demo --src-path app.zip --type zip
az webapp update -n <アプリ名> -g rg-fdhost-demo --https-only true --client-affinity-enabled true
.\create-fd.ps1 -App <アプリ名> -Ep <エンドポイント名>
```
エンドポイントが応答するまで十数分かかることがある（その間は404）。

```bash
FD_HOST=<エンドポイントのホスト名> APP_HOST=<アプリ名>.azurewebsites.net bash test.sh
```

## 片付け
```powershell
az group delete -n rg-fdhost-demo --yes
```
