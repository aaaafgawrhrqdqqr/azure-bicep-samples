# Traffic Manager のルーティング方法を 6 種類並べて確かめる

記事：Traffic Managerのルーティング方法とは｜6種類の選び方（たいやきまんの技術備忘録）

東日本（A）と米国西部 2（B）の Storage 静的 Web サイトを外部エンドポイントにして、
優先順位・重み付け・パフォーマンス・地理的・複数値・サブネットの 6 つのプロファイルを作ります。
各プロファイルの名前を Traffic Manager の権威 DNS（tm1.dns-tm.com）に直接問い合わせ、返ったエンドポイントを A/B で表示します。

## 手順
1. `powershell -NoProfile -File create.ps1`（rg-tmroute-demo を作る。expires タグつき）
2. エンドポイントが Online になるまで 1〜2 分待つ
3. `powershell -NoProfile -File test.ps1 -Count 40`（重み付けは 40 回問い合わせて数える）
4. `powershell -NoProfile -File fail.ps1`（A の index.html を消してプローブを失敗させ、答えが変わるまでの時間を測る）
5. `powershell -NoProfile -File recover.ps1`（A を戻し、地理的プロファイルの A を無効にして、答えが変わるまでの時間を測る）

## 設定の要点
- 監視は HTTP・ポート 80・パス /index.html、TTL 60 秒
- 地理的：A=日本（JP）、B=北アメリカ（GEO-NA）。ほかの地域は割り当てなし
- 複数値：エンドポイントは IPv4 アドレス。プローブの Host ヘッダーをカスタム ヘッダーで配信元の名前にする。最大リターン数 2
- サブネット：自分のグローバル IP（/32）を B に。A はアドレス範囲なしのフォールバック

## 片付け
```
az group delete -n rg-tmroute-demo --yes
az group exists -n rg-tmroute-demo
```
