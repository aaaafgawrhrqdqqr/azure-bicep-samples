#!/bin/bash
# Front Door 経由で、ホスト ヘッダーの設定ごとに配信元が受け取る Host と応答を記録する
H=${FD_HOST:?FD_HOST にエンドポイントのホスト名を入れる}
A=${APP_HOST:?APP_HOST に App Service のホスト名を入れる}
show() { echo "== $1"; curl -s -D - -o body.txt "$2" | grep -i -E "^HTTP|^location|^set-cookie|^x-azure-ref" | sed 's/x-azure-ref.*/x-azure-ref: (略)/I'; head -c 200 body.txt | tr -d '\r'; echo; }
show "A 配信元のホスト名（/a/）" "https://$H/a/"
show "B 空欄（/b/）" "https://$H/b/"
show "A のアプリのリダイレクト（Host から作る）" "https://$H/a/login"
show "A のアプリのリダイレクト（X-Forwarded-Host から作る）" "https://$H/a/xlogin"
show "C 配信元へHTTP（HTTPSだけのApp Service）" "https://$H/c/"
show "直接（参考）" "https://$A/a/"
echo "== ARRAffinity の Cookie は Front Door のホスト名で保存されるか（curl の Cookie 保存）"
rm -f jar.txt; curl -s -o /dev/null -c jar.txt "https://$H/a/"; echo "Front Door 経由: $(grep -c ARRAffinity jar.txt 2>/dev/null) 件"
rm -f jar.txt; curl -s -o /dev/null -c jar.txt "https://$A/a/"; echo "直接: $(grep -c ARRAffinity jar.txt 2>/dev/null) 件"
