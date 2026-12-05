# Azure API Center に API と MCP サーバーを登録する（Free プラン）

- 記事：https://taiyakiman1125.com/archives/7558

Free プラン（0 円）の API Center に、REST の API 2 つと MCP サーバー（Microsoft Learn MCP Server）を登録し、検索・ポータル・MCP レジストリで見え方を確かめる。

## 前提
- Azure CLI（`az apic` は apic-extension。初回に自動で入る）
- リソース グループ `rg-apic-demo` を作っておく（API Center は東日本・西日本では提供されていないので、`LOC` はオーストラリア東部など）

```bash
az group create -n rg-apic-demo -l japaneast
```

## 手順
1. `setup.sh`：API Center（Free）、環境、独自メタデータ「担当チーム」（必須）、Petstore API（OpenAPI を取り込み）、Orders API（設計中）、MCP 用の環境を作る
   - 必須のメタデータがあると `az apic api register` は拒否されるため、API を先に作ってから定義を取り込んでいる
2. `mcp.sh`：Microsoft Learn MCP Server を種類 `mcp` で登録し、デプロイを付ける（apic-extension 1.1.0 は `--type mcp` がないので REST の 2024-06-01-preview を使う。ポータルの「資産の登録」⇒「MCP サーバー」でもよい）
3. ポータルの「ポータルの設定」⇒「匿名アクセスを許可する」（検証だけ。本番は Entra ID）
4. `search.sh`：`kind eq 'mcp'` で絞り込み、データ プレーン API と MCP レジストリ（`/workspaces/default/v0.1/servers`）を認証なしで読む
   - 匿名アクセスを有効にしてから約 5 分は 200 と 401 が混ざった

## 片付け
```bash
az group delete -n rg-apic-demo --yes
```
