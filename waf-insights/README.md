# waf-insights

ブログ「たいやきまんの技術備忘録」の記事「Azure WAF Insights の使い方と閉域構成での見え方」で使ったスクリプトです。

https://taiyakiman1125.com/archives/6652

## 前提

- Azure CLI（`az login` 済み）
- bash、curl、openssl（jump.sh のパスワード生成）
- スクリプトはこのフォルダーで実行する（create.sh が cloud-init.yaml を読む）

## 手順

| 順番 | スクリプトまたは操作 | 内容 |
|---|---|---|
| 1 | create.sh | RG、VNet、Web サーバーの VM（vm-web）、Log Analytics（law-wafi）、WAF ポリシー（wafpol-wafi）を作る。vm-web のプライベート IP を表示する |
| 2 | policy.sh | wafpol-wafi を防止モード（Prevention）で有効にする（CLI で作ると Detection・Disabled のため） |
| 3 | App Gateway の作成（このフォルダーにスクリプトはありません） | パブリック IP を持つ App Gateway（WAF_v2）を作り、wafpol-wafi を関連付ける。traffic.sh はパブリック IP 名 agw-wafi-ip を参照する |
| 4 | ポータル：App Gateway ⇒ 診断設定 | Access Log と Firewall Log を law-wafi に送る（ターゲット テーブルはリソース固有） |
| 5 | traffic.sh | 通常の 2 種類と攻撃を模した 3 種類のパスに、20 秒おきに要求を送る（既定 20 回） |
| 6 | ポータル：WAF ポリシー ⇒ 分析情報 ⇒ 監視／調査 | ログは届くまで数分かかる。開いた直後は少なく見えるので更新する |
| 7 | feature.sh | 機能 EnableApplicationGatewayNetworkIsolation を登録する（プライベート IP だけの App Gateway に必要） |
| 8 | private-net.sh | サブネット snet-agw-priv、snet-pe（/27）、snet-jump を作る |
| 9 | jump.sh | VNet の中の Windows VM（vm-jump）を作る。パスワードは生成して表示しないので、Bastion でサインインするときは PW の行を自分で決めた値に替える |
| 10 | policy-priv.sh | 閉域用の WAF ポリシー wafpol-priv を作り、防止モードで有効にする |
| 11 | delegate.sh | snet-agw-priv を Microsoft.Network/applicationGateways に委任する |
| 12 | agw-priv.sh | プライベート IP（10.40.4.10）だけの App Gateway agw-priv を作る。`--servers 10.40.1.4` は手順 1 で表示された vm-web の IP に合わせる |
| 13 | ポータル：AMPLS（ampls-wafi）を作る | クエリとインジェストのアクセス モードを「プライベートのみ」にする |
| 14 | ampls-pe.sh | law-wafi を AMPLS に追加し、プライベート エンドポイントと 5 つのプライベート DNS ゾーンを作る |
| 15 | ポータル：Log Analytics ⇒ ネットワークの分離 | 取り込みとクエリを「制限されたパブリック受信」にする。反映には少し時間がかかる |
| 16 | q.sh | 引数の KQL を Log Analytics の API で実行する。閉じたあとは外の PC から NspValidationFailedError になる |
| 17 | diag-priv.sh | agw-priv の診断設定をリソース固有のテーブルで law-wafi に作る |
| 18 | traffic-priv.sh | vm-web から agw-priv に 5 種類のパスを 10 回ずつ送る |
| 19 | ポータル：外の PC から wafpol-priv の分析情報を開く | ログのビューはエラーなしで 0 件、メトリックのビューは表示される |
| 20 | dns-jump.sh | vm-jump の中で api.loganalytics.io がプライベート エンドポイントの IP に解決されるか確かめる |
| 21 | ポータル：vm-jump に Bastion で接続し、Edge で分析情報を開く（Bastion はこのフォルダーのスクリプトでは作りません） | 「ローカル ネットワーク上のほかのデバイスへのアクセス」の確認で「許可」を選ぶ |

## 費用

App Gateway（WAF_v2）、Windows VM、プライベート エンドポイントは時間単位で料金がかかります。確かめ終わったらすぐに片付けてください。

## 片付け

```bash
az group delete -n rg-wafi-demo --yes
```

機能 EnableApplicationGatewayNetworkIsolation の登録はサブスクリプションに残ります。
