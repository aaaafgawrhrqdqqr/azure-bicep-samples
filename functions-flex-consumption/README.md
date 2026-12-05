- 記事：https://taiyakiman1125.com/archives/7570

# Azure Functions の Flex Consumption と従量課金を比べる

東日本に、同じ HTTP 関数（Node.js 22）を 3 つの関数アプリに置き、手元の PC から呼んで比べます。

- `fx-flex-*` … Flex Consumption（2,048 MB、オンデマンドだけ）
- `fx-ready-*` … Flex Consumption（2,048 MB、HTTP グループに常時準備完了 1 台）
- `fx-cons-*` … 従量課金（Windows、Y1）

関数は `?ms=` で指定した時間（最大 5,000 ミリ秒）だけ待ってから、起動 ID（boot）・インスタンス名（inst）・起動からの秒数を返します。

## 手順
1. `cd app && npm install && cd ..` のあと、`app` の中身（host.json、package.json、src、node_modules）を zip にして `app.zip` を作る
   - Windows では `C:\Windows\System32\tar.exe -a -c -f ..\app.zip host.json package.json src node_modules`（Git Bash の tar では zip にならない）
2. `S=1234 ./create.sh` … リソース グループ `rg-fx-demo`、ストレージ アカウント、3 つの関数アプリを作ってデプロイし、`hosts.json` を書く
3. `python probe.py start 2 1` … 3 つを同時に呼んで応答時間と起動 ID を見る
4. `python load.py flex 100 60 1000`、`python load.py cons 100 60 1000` … 同時 100 本で 60 秒かけ、5 秒ごとの応答数とインスタンス数を `load-*.log` に書く
5. `python schedule.py 5 10 20 30` … 5・10・20・30 分放置したあとに 3 つを同時に呼ぶ（`probe.log`）
6. `S=1234 ./always-ready-off.sh` … 測り終えたら常時準備完了を外す（待機中も 2 GB 1 台で 1 日約 0.69 USD かかる）

HTTP のコンカレンシーを明示するときは次のとおり（アプリが再起動します）。
```
az functionapp scale config set -g rg-fx-demo -n fx-flex-1234 --trigger-type http --trigger-settings perInstanceConcurrency=16
```

## 片付け
```
az group delete -n rg-fx-demo --yes
```
