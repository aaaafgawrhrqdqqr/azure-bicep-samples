# pqc-app-service-tls

ブログ「たいやきまんの技術備忘録」の記事「NSA が急かす耐量子暗号、Microsoft と Azure はどうする？」で使ったスクリプトです。

- 記事：https://taiyakiman1125.com/ （公開後にリンクを入れます）

## 前提

- Azure CLI（`az login` 済み）
- bash
- OpenSSL 3.5 以降（ML-KEM のハイブリッド グループ X25519MLKEM768 を提示できるもの。`openssl version` で確かめる）

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| 1 | `bash create.sh` | rg-pq-demo、無料（F1）の Linux の App Service プラン、Web アプリを西日本に作り、既定のホスト名を表示する |
| 2 | `bash tls.sh <ホスト名>` | TLS 1.3 で X25519MLKEM768、X25519、両方の順に提示し、交渉されたグループを表示する |
| 3 | `bash groups.sh <ホスト名>` | P-256、P-384、TLS 1.2 なども含めて、組み合わせごとの結果を 1 行ずつ表示する |

- App Service 側に設定はありません。TLS 1.3 のクライアントがハイブリッド グループを提示すると、自動で交渉されます。
- 記事の検証（2026 年 12 月、西日本）では、TLS 1.3 で X25519 だけを提示すると `alert protocol version` で失敗し、P-256 と P-384 ではつながりました。

## 片付け

```bash
az group delete -n rg-pq-demo --yes
```
