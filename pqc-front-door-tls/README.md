# pqc-front-door-tls

ブログ「たいやきまんの技術備忘録」の記事「Front Door と App Service の耐量子鍵交換を比べる」で使ったスクリプトです。

- 記事：https://taiyakiman1125.com/ （公開後にリンクを入れます）

## 前提

- Azure CLI（`az login` 済み）
- bash
- OpenSSL 3.5 以降（`openssl version` で確かめる）

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | `bash create.sh` | rg-fd-demo、配信元の App Service（F1、西日本）、Front Door Standard（プロファイル、エンドポイント、配信元グループ、配信元、ルート）を作る。エンドポイントのホスト名を表示する |
| 2 | 10〜20 分待つ | ルートが配信元に届くまで待つ（TLS の確認だけなら、作成の直後からできた） |
| 3 | `bash each.sh <エンドポイントのホスト名>` | TLS 1.3 でグループを 1 つずつ提示し、つながったかを表示する |
| 4 | `bash each.sh <App Service のホスト名>` | 同じ確認を App Service に対して行い、比べる |
| 5 | ポータル：Front Door ⇒「ドメイン」⇒「追加」 | 「TLS キー交換ポリシー」で、標準・拡張・カスタムの選択肢を見る（カスタム ドメインが要る。既定の Front Door ドメインは常に標準） |

- `create.sh` の先頭の `export MSYS_NO_PATHCONV=1` は、Git Bash（Windows）で `--probe-path /` がパスに変換されないようにするためのものです。

## 費用

Front Door Standard には月額の基本料金がかかります（記事の時点の価格 API で、月 5,568 円）。確かめ終わったらすぐに片付けてください。

## 片付け

```bash
az group delete -n rg-fd-demo --yes
```
