#!/usr/bin/env bash
# SQL Databaseの管理者パスワードの検証用：論理サーバーだけ（データベースは作らない＝無料）
# パスワードはスクリプトの中で作り、ファイル（$PWDIR）にだけ置く。画面には出さない
set -e
export MSYS_NO_PATHCONV=1
RG=rg-sqlpw-demo; L=japaneast; SV=${SV:-sqlpw-demo-1231}; ADMIN=sqladminuser
PWDIR=${PWDIR:?PWDIR is required}
python -c "import secrets,string;a=string.ascii_letters+string.digits;print(''.join(secrets.choice(a) for _ in range(20))+'aA1!')" > "$PWDIR/pw1"
az group create -n $RG -l $L --tags expires=2027-01-01 purpose=sql-admin-password-test -o none
az sql server create -g $RG -n $SV -l $L -u $ADMIN -p "$(cat "$PWDIR/pw1")" -o none
MYIP=$(curl -s -4 https://api.ipify.org)
az sql server firewall-rule create -g $RG -s $SV -n allow-my-ip --start-ip-address $MYIP --end-ip-address $MYIP -o none
az sql server show -g $RG -n $SV --query "{name:name,admin:administratorLogin,fqdn:fullyQualifiedDomainName}" -o tsv
