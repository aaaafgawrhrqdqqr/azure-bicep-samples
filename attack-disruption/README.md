# 自動攻撃の中断と、Defender for Endpoint の自動調査（AIR）の今

- 記事：https://taiyakiman1125.com/archives/7296

自動攻撃の中断は、実際の高度な攻撃（ランサムウェア、BEC、AiTM など）を高い確度で見つけたときにだけ動く。
Microsoft はこれを試しに起こす方法を公開していない。
また、Defender for Endpoint の自動調査（AIR）は 2026 年 9 月 1 日から、別の調査としては動かず、手動でも起動できなくなった
（Defender for Office 365 の AIR は引き続き使える）。
ここでは、公式の検出テストでアラートとインシデントを起こし、今のアラート、インシデント、アクション センターの流れと、
代わりに案内されている「ウイルス対策スキャンの実行」を確かめる。

## 前提
- Microsoft 365 E5（Defender for Endpoint P2）
- VM は Intune に登録し、Defender for Endpoint にオンボード済み（`endpoint-dlp` の README の手順 1〜4 と同じ。登録は mdmId で自動、ポリシーはデバイス グループに割り当てる）

## 手順
| # | やること | ファイル／場所 | 確かめること |
|---|---|---|---|
| 1 | VM を作り、登録とオンボードを済ませる | `create-vm.sh`、`check-device.ps1` | Sense=Running、OnboardingState=1、MsSenseDllVersion |
| 2 | 攻撃の中断の前提を見る（変更しない） | Defender ⇒ 設定 ⇒ エンドポイント ⇒ デバイス グループ（修復レベル）、自動応答の除外 | 既定の値 |
| 3 | 検出テストを実行する | `detection-test.ps1`（run-command） | アラートとインシデントができるまでの時間 |
| 4 | インシデントを見る | Defender ⇒ インシデント | 調査（Investigations）タブの有無、攻撃の中断のタグがないこと |
| 5 | デバイスのページで「ウイルス対策スキャンの実行」（クイック） | Defender ⇒ デバイス ⇒ VM | アクション センターの履歴に出る |
| 6 | 高度な追求で確かめる | `queries.kql` | アラートとスキャンの記録 |
| 7 | インシデントを閉じて片付ける | Defender、`cleanup.sh` | |

```bash
az vm run-command invoke -g rg-ep-demo -n vm-ep-win11 --command-id RunPowerShellScript --scripts @detection-test.ps1 --query "value[0].message" -o tsv
```

## 費用
`endpoint-dlp` の README と同じ（VM・ディスク・パブリック IP と、画面を見る間の Bastion Basic 約 30.2 円／時）。

## 片付け
| 順 | やること | 場所 |
|---|---|---|
| 1 | 検出テストのインシデントを「解決済み」にする（分類：情報、予期されたアクティビティ） | Defender ⇒ インシデント |
| 2 | Azure のリソース | `cleanup.sh` |
