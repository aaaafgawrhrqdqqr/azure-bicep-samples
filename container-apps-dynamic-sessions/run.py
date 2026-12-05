# 動的セッション（コード インタープリター）を REST で呼ぶ小さなスクリプト
# 使い方: python run.py <identifier> <code ファイル or -c "コード"> ; 環境変数 POOL_EP にプールの管理エンドポイント
import json, os, subprocess, sys, time, urllib.request, urllib.error
EP = os.environ["POOL_EP"]
API = os.environ.get("API_VERSION", "2025-10-02-preview")

def token():
    return subprocess.check_output(
        "az account get-access-token --resource https://dynamicsessions.io --query accessToken -o tsv",
        shell=True, text=True).strip()

def call(method, path, ident=None, body=None, tok=None):
    url = f"{EP}/{path}?api-version={API}" + (f"&identifier={ident}" if ident else "")
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(url, data=data, method=method)
    req.add_header("Authorization", "Bearer " + (tok or token()))
    if data: req.add_header("Content-Type", "application/json")
    t = time.time()
    try:
        with urllib.request.urlopen(req, timeout=300) as r:
            txt = r.read().decode(); st = r.status; hd = dict(r.headers)
    except urllib.error.HTTPError as e:
        txt = e.read().decode(); st = e.code; hd = dict(e.headers)
    return st, round(time.time() - t, 2), txt, hd

if __name__ == "__main__":
    ident = sys.argv[1]
    code = sys.argv[3] if sys.argv[2] == "-c" else open(sys.argv[2], encoding="utf-8").read()
    st, sec, txt, hd = call("POST", "executions", ident,
        {"codeInputType": "inline", "executionType": "synchronous", "code": code})
    print(f"HTTP {st}  {sec}s")
    print(txt[:1500])
    if os.environ.get("SHOW_HEADERS"):
        for k, v in hd.items(): print("  ", k, ":", v)
