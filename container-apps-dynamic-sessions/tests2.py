# ファイルのアップロード・一覧・ダウンロード、セッションの一覧・取得・削除、最大セッション数
import json, sys, urllib.request, urllib.error
from run import call, token, EP, API
tok = token()
A = "user-a02"
def raw(method, path, ident=None, data=None, ctype=None):
    url = f"{EP}/{path}?api-version={API}" + (f"&identifier={ident}" if ident else "")
    req = urllib.request.Request(url, data=data, method=method)
    req.add_header("Authorization", "Bearer " + tok)
    if ctype: req.add_header("Content-Type", ctype)
    try:
        with urllib.request.urlopen(req, timeout=60) as r: return r.status, r.read().decode(errors="replace")
    except urllib.error.HTTPError as e: return e.code, e.read().decode(errors="replace")
step = sys.argv[1]
if step == "files":
    b = "----dynboundary"
    csv = "month,sales\n10,120\n11,150\n12,210\n".encode()
    body = (f"--{b}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"sales.csv\"\r\nContent-Type: text/csv\r\n\r\n").encode() + csv + f"\r\n--{b}--\r\n".encode()
    print("upload", raw("POST", "files", A, body, "multipart/form-data; boundary=" + b))
    print("list", raw("GET", "files", A))
    st, sec, txt, _ = call("POST", "executions", A, {"codeInputType": "inline", "executionType": "synchronous",
        "code": "import pandas as pd\ndf = pd.read_csv('/mnt/data/sales.csv')\ndf['sales'].plot(kind='bar').get_figure().savefig('/mnt/data/chart.png')\nprint(df['sales'].sum())"}, tok)
    print("exec", st, txt[:400])
    st, t = raw("GET", "files/chart.png/content", A); print("download chart.png", st, len(t))
if step == "list":
    for p in ("listSessions", ".management/listSessions"):
        print(p, raw("GET", p))
    print("get", raw("GET", "session", A))
if step == "max":
    for i in range(1, 6):
        st, sec, txt, hd = call("POST", "executions", f"user-c0{i}", {"codeInputType": "inline", "executionType": "synchronous", "code": "print('ok')"}, tok)
        print(f"user-c0{i}", st, sec, txt[:300], hd.get("x-ms-new-allocation"))
if step.startswith("delete:"):
    print("delete", raw("DELETE", "session", step.split(":")[1]))
