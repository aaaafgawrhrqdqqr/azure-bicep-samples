# 動的セッションの動きを確かめる（状態の保持、セッションの分離、送信の遮断、ファイル、一覧、削除）
import json, sys, uuid, urllib.request
from run import call, token, EP, API
tok = token()
def run(ident, code, label):
    st, sec, txt, hd = call("POST", "executions", ident,
        {"codeInputType": "inline", "executionType": "synchronous", "code": code}, tok)
    try:
        r = json.loads(txt); res = r.get("result", {})
        out = (res.get("stdout") or "") + (res.get("stderr") or "") + str(res.get("executionResult") or "")
        print(f"[{label}] HTTP {st} {sec}s status={r.get('status')} ms={res.get('executionTimeInMilliseconds')}\n  " + out.strip().replace("\n", "\n  ")[:800])
    except Exception:
        print(f"[{label}] HTTP {st} {sec}s {txt[:500]}")
    return hd
A, B = "user-a02", "user-b01"
step = sys.argv[1] if len(sys.argv) > 1 else "all"
if step in ("all", "state"):
    run(A, "import sys, platform, socket, os\nx = 42\nopen('/mnt/data/a.txt','w').write('secret of A')\nprint(sys.version.split()[0], platform.platform(), socket.gethostname(), os.cpu_count())", "A-1 変数とファイル")
    run(A, "print('x =', x); print(os.listdir('/mnt/data'))", "A-2 同じ識別子")
    run(B, "import os, socket\nprint(socket.gethostname()); print(os.listdir('/mnt/data'))\nprint(x)", "B-1 別の識別子")
if step in ("all", "egress"):
    run(A, "import urllib.request\ntry:\n    print(urllib.request.urlopen('https://www.microsoft.com', timeout=10).status)\nexcept Exception as e:\n    print(type(e).__name__, e)", "A-3 送信")
if step in ("all", "pkgs"):
    run(A, "import numpy, pandas, sklearn, matplotlib\nprint(numpy.__version__, pandas.__version__, sklearn.__version__, matplotlib.__version__)\nimport pandas as pd\ndf = pd.DataFrame({'v':[3,1,4,1,5,9,2,6]})\nprint(df.describe().loc[['mean','max']].to_dict())", "A-4 パッケージ")
if step in ("all", "headers"):
    hd = run(A, "print(sum(range(10**7)))", "A-5 ヘッダー")
    for k, v in hd.items(): print("   ", k, ":", v)
