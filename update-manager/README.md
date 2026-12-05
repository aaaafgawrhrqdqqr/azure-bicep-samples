# Azure Update Manager を試す（定期評価・1 回限りの更新・スケジュール・Policy）

- 記事：https://taiyakiman1125.com/archives/7516

Windows Server 2022 と Ubuntu 22.04 の VM を 1 台ずつ作り、Azure Update Manager で評価と適用を試す。

## 手順の順番

| 順 | やること | ファイル |
|---|---|---|
| 1 | リソース グループ・VNet・VM 2 台を作る（パブリック IP なし） | `create.sh`（`ADMIN_PASSWORD` を環境変数で渡す） |
| 2 | 定期評価とパッチ オーケストレーション（カスタマー マネージド スケジュール）を設定する | ポータル（Update Manager ⇒ マシン ⇒ 設定の更新） |
| 3 | 更新プログラムの確認（その場の評価）と 1 回限りの更新 | ポータル（更新プログラムの確認 ⇒ 1 回限りの更新）。評価だけなら `assess.sh` でも同じ |
| 4 | メンテナンス構成を作り、VM を関連付ける | ポータル（スケジュールの更新 ⇒ 新しいスケジュールの作成） |
| 5 | 結果（履歴）を Resource Graph で見る。1 回限りの更新と重なって失敗した VM は、開始時刻をずらしてもう一度 | `history.sh`・`reschedule.sh` |
| 6 | 定期評価の組み込みポリシーを RG に割り当てる | `policy.sh` |
| 7 | 新しい VM を作り、assessmentMode が自動で入るか見る | `new-vm.sh` |
| 8 | 片付け | `cleanup.sh` |

Git Bash で動かすときは `MSYS_NO_PATHCONV=1` を付ける（スクリプトの中で設定済み）。

## 片付け

`cleanup.sh` で、ポリシーの割り当てとリソース グループ（メンテナンス構成・VM を含む）を消す。
