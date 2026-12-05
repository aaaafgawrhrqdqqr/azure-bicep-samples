# 攻撃面の縮小（ASR）ルールとデバイス制御を Intune から配る

- 記事：https://taiyakiman1125.com/archives/7303

Intune のエンドポイント セキュリティ（攻撃面の縮小）で、ASR ルールとデバイス制御（プリンター）を Azure の Windows 11 VM に配り、
Microsoft が公開しているデモのテスト ファイルで、監査とブロックの違い、Defender ポータルの ASR レポートへの出方を確かめる。

## 前提
- Microsoft 365 E5（Intune、Defender for Endpoint P2）
- VM は Intune に登録し、Defender for Endpoint にオンボード済み（`endpoint-dlp` の README の手順 1〜4 と同じ。登録は mdmId で自動、ポリシーはデバイス グループに割り当てる）
- テスト ファイルは Microsoft Learn「攻撃面の縮小 (ASR) ルールのデモンストレーション」のもの（demo.wd.microsoft.com）。
  検証用の VM 以外では実行しない

## 手順
| # | やること | ファイル／場所 | 確かめること |
|---|---|---|---|
| 1 | VM を作り、登録とオンボードを済ませる | `create-vm.sh`、`check-device.ps1` | Sense=Running、OnboardingState=1 |
| 2 | ASR ポリシーを作る（2 つのルールを監査） | Intune ⇒ エンドポイント セキュリティ ⇒ 攻撃面の縮小 ⇒ 攻撃の回避規則 | 割り当ては検証用のデバイス グループだけ |
| 3 | VM に届いたか見る | `get-asr.ps1`（run-command） | Action=2（監査） |
| 4 | テスト ファイルを実行する | `asr-test.ps1 Rule=obfuscated`／`Rule=scriptinternet` | イベント 1122（監査） |
| 5 | ポリシーをブロックに変えて、もう一度実行する | Intune、`get-asr.ps1`、`asr-test.ps1` | Action=1、イベント 1121 |
| 6 | Defender ポータルで見る | レポート ⇒ 攻撃面の縮小ルール（/asr）、高度な追求 `queries.kql` | 検出タブ、構成タブ |
| 7 | デバイス制御のポリシーを作る（「ファイルに出力」のプリンターを拒否） | Intune ⇒ 攻撃面の縮小 ⇒ デバイス制御 と 再利用可能な設定 | 下の表 |
| 8 | VM の中でメモ帳から「Microsoft Print to PDF」で印刷する | Bastion のセッション | 印刷が止まる（イベント 871。オプション「なし」では通知は出ない） |
| 9 | 片付け | `cleanup.sh`、Intune のポリシー | |

```bash
az vm run-command invoke -g rg-ep-demo -n vm-ep-win11 --command-id RunPowerShellScript --scripts @get-asr.ps1 --query "value[0].message" -o tsv
az vm run-command invoke -g rg-ep-demo -n vm-ep-win11 --command-id RunPowerShellScript --scripts @asr-test.ps1 --parameters Rule=obfuscated --query "value[0].message" -o tsv
```
※同じ VM に run-command を同時に流さない（1 本ずつ）。

## ポリシーの中身（例）
| ポリシー | 設定 |
|---|---|
| ASR（攻撃の回避規則） | 難読化される可能性のあるスクリプトの実行をブロック：監査 → ブロック<br>JavaScript／VBScript によるダウンロードした実行可能コンテンツの起動をブロック：監査 → ブロック |
| デバイス制御の再利用可能な設定 | プリンター デバイス：PrinterConnectionId = File（Microsoft Print to PDF など） |
| デバイス制御 | 上のグループに対して「拒否」（アクセス マスク：印刷）、オプション「なし」 |

## 費用
`endpoint-dlp` の README と同じ（VM・ディスク・パブリック IP と、画面を見る間の Bastion Basic 約 30.2 円／時）。

## 片付け
| 順 | 消すもの | 場所 |
|---|---|---|
| 1 | ASR ポリシー、デバイス制御のポリシーと再利用可能な設定 | Intune ⇒ エンドポイント セキュリティ ⇒ 攻撃面の縮小 |
| 2 | Azure のリソース | `cleanup.sh` |
