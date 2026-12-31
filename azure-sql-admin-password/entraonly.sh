#!/usr/bin/env bash
# Entra管理者を設定し、Microsoft Entraのみの認証をオンにして、SQL認証とパスワード変更がどうなるかを見る
export MSYS_NO_PATHCONV=1
RG=rg-sqlpw-demo; SV=${SV:-sqlpw-demo-1231}; ADMIN=sqladminuser; PWDIR=${PWDIR:?}
OID=$(az ad signed-in-user show --query id -o tsv); UPN=$(az ad signed-in-user show --query userPrincipalName -o tsv)
az sql server ad-admin create -g $RG -s $SV -u "$UPN" -i "$OID" -o none && echo "$(date +%T) entra admin set"
az sql server ad-only-auth enable -g $RG -n $SV -o none && echo "$(date +%T) entra-only enabled"
for i in 1 2 3; do echo -n "sql auth (pw3): "; python -X utf8 connect.py $SV $ADMIN "$PWDIR/pw3" | cut -c1-200; sleep 10; done
python -c "import secrets,string;a=string.ascii_letters+string.digits;print(''.join(secrets.choice(a) for _ in range(20))+'dD4&')" > "$PWDIR/pw4"
echo "== パスワード変更（Entraのみの認証がオン）"
az sql server update -g $RG -n $SV -p "$(cat "$PWDIR/pw4")" -o none 2>&1 | grep -v -i warning | cut -c1-300; echo "rc=$? $(date +%T)"
az sql server show -g $RG -n $SV --query "{admin:administratorLogin,adOnly:administrators.azureAdOnlyAuthentication}" -o tsv
