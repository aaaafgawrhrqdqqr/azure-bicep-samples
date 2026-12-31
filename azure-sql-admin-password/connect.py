# SQL認証でmasterにつなぐ。使い方: python connect.py <サーバー名> <ログイン名> <パスワードのファイル>
import sys, pyodbc, time
sv, user, pwfile = sys.argv[1:4]
pw = open(pwfile, encoding="utf-8").read().strip()
cs = f"DRIVER={{SQL Server}};SERVER=tcp:{sv}.database.windows.net,1433;DATABASE=master;UID={user};PWD={pw};Encrypt=yes"
t = time.strftime("%H:%M:%S")
try:
    c = pyodbc.connect(cs)
    r = c.cursor().execute("SELECT SUSER_SNAME(), CAST(SERVERPROPERTY('IsExternalAuthenticationOnly') AS int)").fetchone()
    print(t, "OK", r[0], "EntraOnly=", r[1])
except pyodbc.Error as e:
    print(t, "NG", str(e.args[1])[:220])
