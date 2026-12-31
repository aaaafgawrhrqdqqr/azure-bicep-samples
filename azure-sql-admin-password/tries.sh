#!/usr/bin/env bash
# ①つないだままの接続 ②弱いパスワード ③管理者のログイン名の変更
export MSYS_NO_PATHCONV=1
RG=rg-sqlpw-demo; SV=${SV:-sqlpw-demo-1231}; ADMIN=sqladminuser; PWDIR=${PWDIR:?}
SUB=$(az account show --query id -o tsv)
python -c "import secrets,string;a=string.ascii_letters+string.digits;print(''.join(secrets.choice(a) for _ in range(20))+'cC3%')" > "$PWDIR/pw3"
echo "== ① 接続を開いたままパスワードを変える"
python -X utf8 - "$SV" "$ADMIN" "$PWDIR/pw2" "$RG" "$PWDIR/pw3" <<'PY'
import sys, pyodbc, subprocess, time
sv, user, pwf, rg, pw3f = sys.argv[1:6]
pw = open(pwf).read().strip()
c = pyodbc.connect(f"DRIVER={{SQL Server}};SERVER=tcp:{sv}.database.windows.net,1433;DATABASE=master;UID={user};PWD={pw};Encrypt=yes")
print(time.strftime("%T"), "open:", c.cursor().execute("SELECT @@SPID").fetchone()[0] is not None)
subprocess.run(f'az sql server update -g {rg} -n {sv} -p "{open(pw3f).read().strip()}" -o none', shell=True, check=True)
print(time.strftime("%T"), "password changed")
for i in range(3):
    time.sleep(20)
    try: print(time.strftime("%T"), "same connection query OK:", c.cursor().execute("SELECT SUSER_SNAME()").fetchone()[0])
    except pyodbc.Error as e: print(time.strftime("%T"), "same connection NG", str(e.args[1])[:150])
PY
echo -n "new connection with old pw2: "; python -X utf8 connect.py $SV $ADMIN "$PWDIR/pw2" | cut -c1-90
echo -n "new connection with pw3: "; python -X utf8 connect.py $SV $ADMIN "$PWDIR/pw3" | cut -c1-90
echo "== ② 弱いパスワード（短い・数字だけ）"
az sql server update -g $RG -n $SV -p "12345678" -o none 2>&1 | grep -v -i warning | cut -c1-300
echo "== ③ ログイン名を変える（REST PATCH administratorLogin）"
az rest --method patch --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG/providers/Microsoft.Sql/servers/$SV?api-version=2023-08-01" \
  --body '{"properties":{"administratorLogin":"newadmin"}}' 2>&1 | grep -o -E '"(code|message)": ?"[^"]*"|ERROR.{0,250}' | head -4 | sed "s/$SUB/<sub>/g"
sleep 20
echo -n "admin login after: "; az sql server show -g $RG -n $SV --query administratorLogin -o tsv
