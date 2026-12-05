- 記事：https://taiyakiman1125.com/archives/7546

# Container Apps の動的セッション（コード インタープリター）を試す

東日本に Python のセッション プールを作り、REST と MCP からコードを動かして、状態の保持・分離・送信の遮断・最大数・実行の上限を確かめます。

## 手順
1. `./create.sh` … リソース グループ `rg-dyn-demo` とセッション プール `dyn-pool` を作り、最後に `export POOL_EP=...` を表示（それを実行する）
2. `python run.py user-a01 -c "print('hello')"` … 1 回コードを実行する（Entra のトークンは `az account get-access-token --resource https://dynamicsessions.io` で取る）
3. `python tests.py all` … 同じ識別子で変数とファイルが残ること、別の識別子からは見えないこと、外へ出られないこと、入っているパッケージ
4. `python tests2.py files` … `/mnt/data` へのアップロード、一覧、グラフの PNG のダウンロード
5. `python tests2.py list` … セッションの一覧と 1 つの取得（`expireAt` は最後の要求のクールダウン秒後）
6. `python tests2.py max` … 最大 5 を超えると 429（SessionsCountExceedsLimit）。`python tests2.py delete:<識別子>` で 1 つ消す
7. `RG=rg-dyn-demo POOL=dyn-pool bash mcp.sh` … プールの MCP サーバー（プレビュー）で Python を実行（API キーは表示しない）
8. ポータルの「プレイグラウンド」でも同じようにコードを実行できます

料金は割り当てたセッション 1 つにつき 1 時間単位で 0.03 USD（東日本、2026年12月）。プールだけなら 0 円です。

## 片付け
```
az group delete -n rg-dyn-demo --yes
```
プールのスコープのロールの割り当ても一緒に消えます。
