#!/usr/bin/env bash
# Entraのみの認証をオフに戻し、元のパスワードとパスワード変更が使えるかを見る
export MSYS_NO_PATHCONV=1
RG=rg-sqlpw-demo; SV=${SV:-sqlpw-demo-1231}; ADMIN=sqladminuser; PWDIR=${PWDIR:?}
az sql server ad-only-auth disable -g $RG -n $SV -o none && echo "$(date +%T) entra-only disabled"
echo -n "sql auth (pw3, オンの前のパスワード): "; python -X utf8 connect.py $SV $ADMIN "$PWDIR/pw3" | cut -c1-120
az sql server update -g $RG -n $SV -p "$(cat "$PWDIR/pw4")" -o none && echo "$(date +%T) password changed to pw4"
echo -n "sql auth (pw4): "; python -X utf8 connect.py $SV $ADMIN "$PWDIR/pw4" | cut -c1-120
