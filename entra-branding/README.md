# Entraの会社のブランドとカスタムCSSを確かめる

ブログ記事「Entraの会社のブランドとは｜カスタムCSSが使えなくなる条件」の検証に使ったファイルです。

| ファイル | 内容 |
|---|---|
| branding.ps1 | Microsoft Graphで、会社のブランドを読む・バナー ロゴとカスタムCSSを送る・元に戻す |
| login-watch.mjs | サインイン画面を一定間隔で開き直し、設定した文字が出る（消える）までの時間を測る（ヘッドレスChrome） |

## 手順

1. Microsoft Entra管理センターの［会社のブランド化］⇒［既定のサインイン］⇒［カスタマイズ］で、ページの背景色、ユーザー名のヒント、サインイン ページのテキストを入れて作成する。
2. 反映を見張る（`contoso.onmicrosoft.com` は自分のテナントのドメインに置き換える）。

```powershell
node .\login-watch.mjs "https://myapps.microsoft.com/?whr=contoso.onmicrosoft.com" "サインイン ページのテキストに入れた文字" .\out 30 60
```

3. ロゴとカスタムCSSを送る。

```powershell
.\branding.ps1 -Mode logo -File .\banner.png
.\branding.ps1 -Mode css  -File .\test.css
.\branding.ps1 -Mode show
```

4. 元に戻し、消えるまで見張る。

```powershell
.\branding.ps1 -Mode reset
node .\login-watch.mjs "https://myapps.microsoft.com/?whr=contoso.onmicrosoft.com" "サインイン ページのテキストに入れた文字" .\out2 30 60 --absent
```

会社のブランドはテナント全体のサインイン画面に効きます。検証用のテナントで試してください。
