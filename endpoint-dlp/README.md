# エンドポイント DLP（Microsoft Purview）を Azure の Windows VM で試す

- 記事：https://taiyakiman1125.com/archives/7288

Intune と Defender for Endpoint にオンボードした Windows 11 の VM で、カード番号を含むファイルの
クリップボードへのコピーなどをエンドポイント DLP のポリシーでブロックし、どう動くかと記録を確かめる。

## 前提
- Microsoft 365 E5（または Microsoft Purview と Defender for Endpoint P2、Intune のライセンス）
- Defender for Endpoint への組み込み：Intune の EDR ポリシー（Defender と Intune の接続が要る）か、ローカル スクリプト
  - ローカル スクリプトは、組み込みの画面で OS を「Windows 10 と Windows 11」にすると選べる（「Windows」のままだと Defender 展開ツールだけが出る）
  - パッケージには組織固有の情報が入るので、リポジトリに置かず、使ったら消す
- VM は `create-vm.sh` の AADLoginForWindows（mdmId 付き）で Entra 参加と Intune 登録を同時に行う。ユーザーなしのデバイスなので、ポリシーはデバイス グループに割り当てる
- Purview の「設定」⇒「デバイスのオンボード」⇒「デバイス」で、デバイスの監視をオンにしておく
- Azure CLI（Git Bash）。Bastion のコマンドは `bastion` 拡張を使う
- 東日本。Bastion は VM の中の画面（DLP の通知など）を見るときだけ使う。検証では Developer がタイムアウトしたので Basic を使った

## 手順
| # | やること | ファイル／場所 | 確かめること |
|---|---|---|---|
| 1 | VM と Bastion を作る（既定は Basic。`BASTION_SKU=Developer` で無料の Developer） | `create-vm.sh` | VM が動いている、AADLoginForWindows が成功 |
| 2 | Intune に登録されたことを確かめる（mdmId により自動。会社所有・ユーザーなし） | `check-device.ps1`（run-command）、Intune 管理センター | IntuneEnrollmentState=1 |
| 3 | Entra のセキュリティ グループ（割り当て済み）に VM のデバイスだけを入れる | Entra 管理センター | メンバーは VM の 1 台だけ |
| 4 | Defender for Endpoint に組み込む。Intune の EDR ポリシー（コネクタから自動）を手順 3 のグループに割り当てるか、Defender ポータルのローカル スクリプトを run-command で実行する | Intune、または Defender ⇒ 設定 ⇒ エンドポイント ⇒ オンボーディング、`check-device.ps1` | Sense=Running、OnboardingState=1 |
| 5 | Purview の「デバイス」にデバイスが出るのを確かめる | Purview ポータル | 構成の状態、ポリシーの同期の状態 |
| 6 | エンドポイント DLP の設定で、サービス ドメインを「ブロック」にして検証用のドメインを 1 つ入れる | Purview ⇒ データ損失防止 ⇒ 設定 ⇒ エンドポイントの設定 | 例：自分のテナントの OneDrive のドメイン（試したら消す） |
| 7 | DLP ポリシーを作る（場所はデバイスだけ、ユーザーはすべて、デバイスは手順 3 のグループ） | Purview ポータル | 下の「ポリシーの中身」 |
| 8 | テスト用のファイルを作る | `make-testfile.ps1`（run-command） | cards.txt と plain.txt ができる |
| 9 | VM の中で、cards.txt をメモ帳で開いてコピーする（ここだけ画面が要る。Bastion で入る） | Bastion のセッション | 止まる／通知が出る |
| 10 | アクティビティ エクスプローラーで記録を見る | Purview ⇒ データ損失防止 ⇒ エクスプローラー ⇒ アクティビティ エクスプローラー | ポリシー名とルール、適用モード |
| 11 | 片付け | `cleanup.sh` と下の表 | リソース グループが消えている |

```bash
./create-vm.sh
az vm run-command invoke -g rg-ep-demo -n vm-ep-win11 --command-id RunPowerShellScript --scripts @check-device.ps1 --query "value[0].message" -o tsv
az vm run-command invoke -g rg-ep-demo -n vm-ep-win11 --command-id RunPowerShellScript --scripts @make-testfile.ps1 --query "value[0].message" -o tsv
```

## ポリシーの中身（例）
| 項目 | 値 |
|---|---|
| テンプレート | カスタム ポリシー |
| 場所 | デバイスだけ（ユーザー：すべて、デバイス：検証用のデバイス グループ） |
| 条件 | コンテンツに含まれる：機密情報の種類「クレジット カード番号」 |
| 制限されたクラウド サービス ドメインへのアップロード | ブロック |
| クリップボードにコピー | ブロック |
| 印刷 | ブロック |
| USB リムーバブル デバイス、ネットワーク共有へのコピー | 監査のみ |
| ユーザー通知 | オン |
| ポリシーのモード | すぐにオン（検証用。本番はまずシミュレーション） |

## 検証の結果（2026-12）
| 確かめたこと | 結果 |
|---|---|
| 設定が VM に届くまで | デバイスの監視をオンにしてから約 14 分で、VM に DLP の設定（SenseDlpEnabled など）が書き込まれた |
| ポリシーが届くまで | ポリシーの作成から 17 分以内に、Purview のデバイス一覧で同期が「更新済み」 |
| クリップボード（ブロック） | 止まらなかった（通知なし。ローカルの管理者でも Entra ID のユーザーでも同じ） |
| 記録 | cards.txt の File modified がルールに一致（適用モード Audit）。出るまで 1 時間以上。コピーの記録はなし |

VM は Windows 11 25H2。公式のオンボードの要件の一覧は 24H2 まで。最初の試験のときは DLP のサービス（MpDlpService）がなく、Defender のプラットフォームが 4.18.26100.4 に上がったときに登録された。試すときは、要件の一覧にある OS を使い、Defender を最新にしてからポリシーを作る。

## 費用の目安（東日本、2026 年 12 月の小売価格）
| もの | 単価 | 目安 |
|---|---|---|
| VM Standard_B2s（Windows_Client） | 約 8.7 円／時 | 動かした時間だけ。止めるときは割り当て解除 |
| OS ディスク Standard SSD E10 | 約 1,530 円／月（約 50 円／日） | 割り当て解除しても課金される |
| パブリック IP（Standard） | 約 0.8 円／時 | 割り当て解除しても課金される |
| Bastion Basic | 約 30.2 円／時（＋パブリック IP 約 0.8 円／時） | 画面を見る間だけ。使い終わったら Bastion とパブリック IP を消してよい |
| （Bastion Developer） | 無料 | 検証では接続のたびにタイムアウトした |

## 片付け
| 順 | 消すもの | 場所 |
|---|---|---|
| 1 | DLP ポリシーと、サービス ドメインに入れた検証用のドメイン | Purview ⇒ データ損失防止 ⇒ ポリシー／設定 |
| 2 | Intune のデバイス（削除） | Intune 管理センター ⇒ デバイス |
| 3 | Defender のデバイス（オフボードは不要。VM を消すと非アクティブになる） | Defender ポータル |
| 4 | Entra のデバイスと検証用のデバイス グループ | Entra 管理センター |
| 5 | Azure のリソース | `cleanup.sh` |
