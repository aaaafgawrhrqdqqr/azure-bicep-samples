# sentinel-e5-benefit

- 記事：https://taiyakiman1125.com/archives/7319

Microsoft Sentinel の Microsoft 365 E5 特典（E5・A5・F5・G5 などのユーザー 1 人あたり 1 日 5 MB まで、Entra ID のサインイン ログ・監査ログや Defender XDR の高度な追求のデータの取り込みが無料）が、ワークスペースの Usage・Operation テーブルと課金でどう見えるかを確かめるスクリプトです。

## 前提

- Azure CLI（`az login` 済み）、Git Bash などの bash、Python 3（クエリの JSON 作成に使う）
- 拡張は使わず、`az rest` で REST API を呼びます
- 権限：サブスクリプションの所有者（Sentinel の有効化）、Entra ID のセキュリティ管理者以上（診断設定）
- テナントに Sentinel のワークスペースがまだないと、② で Defender ポータルに自動でオンボードされ、このワークスペースがプライマリになります

## 手順

| 順番 | スクリプト | 内容 |
|---|---|---|
| ① | `./create.sh` | `rg-se-demo`（東日本）に Log Analytics ワークスペース `law-se` を作る（1 日の上限 0.2 GB） |
| ② | `./sentinel.sh` | ワークスペースで Microsoft Sentinel を有効にする（31 日間の無料試用が始まる） |
| ③ | `./entra.sh` | Entra ID の診断設定で、サインイン ログ（4 種）と監査ログをワークスペースへ送る |
| ④ | ポータル | Defender ポータルの「データ コネクタ」で Microsoft Defender XDR の高度な追求のテーブルを選ぶ（任意） |
| ⑤ | `./query.sh n [期間]` | `queries.kql` の n 番目を実行する（①テーブルごとの量と IsBillable、②特典の対象テーブルの _IsBillable、③Operation テーブルの特典の量、④上限との比べ、⑤いつも無料のテーブル） |

`RG`・`LOC`・`WS` は環境変数で変えられます。特典の量は Operation テーブルに 1 日 1 回出るので、③ のあと翌日以降に `./query.sh 3 P31D` で見ます。コスト分析では、メーター「Free Benefit - M365 Defender Data Ingestion」で見られます。

## 費用

- Sentinel の無料試用の 31 日間は、10 GB/日まで Log Analytics の取り込みと Sentinel の分析が 0 円
- 試用のあとは東日本で Sentinel のメーター「Pay-as-you-go Analysis」992.75 円/GB（2026-12 時点、Azure Retail Prices API）。特典の対象の量はここから引かれる
- `create.sh` は 1 日の上限を 0.2 GB にしている

## 片付け

```bash
./entra.sh delete                         # Entra ID の診断設定を消す
az group delete -n rg-se-demo --yes --no-wait
```

Defender ポータルに接続されたワークスペースは、先に Defender ポータルの「設定」⇒「Microsoft Sentinel」⇒「SIEM ワークスペース」で切断してから消します。
