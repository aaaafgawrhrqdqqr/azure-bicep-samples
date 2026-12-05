# 3 つの関数アプリを同時に 1 回ずつ呼び、応答時間と起動 ID を記録する
# 使い方: python probe.py <ラベル> [回数] [間隔秒]
import sys, time, json, urllib.request, datetime, concurrent.futures as cf
APPS = ["flex", "ready", "cons"]
HOSTS = json.load(open("hosts.json"))
LOG = "probe.log"
def call(k):
    t0 = time.time()
    try:
        with urllib.request.urlopen(f"https://{HOSTS[k]}/api/hello?t={t0}", timeout=120) as r:
            b, st = json.loads(r.read()), r.status
    except Exception as e:
        b, st = {"err": str(e)[:80]}, "ERR"
    return k, st, (time.time() - t0) * 1000, b
label = sys.argv[1]; n = int(sys.argv[2]) if len(sys.argv) > 2 else 2; gap = float(sys.argv[3]) if len(sys.argv) > 3 else 1
with open(LOG, "a", encoding="utf-8") as f, cf.ThreadPoolExecutor(3) as ex:
    for i in range(n):
        now = datetime.datetime.now()
        for k, st, ms, b in ex.map(call, APPS):
            line = f"{now:%H:%M:%S} {label} #{i+1} {k:5} {st} {ms:6.0f}ms {json.dumps(b)}"
            print(line); f.write(line + "\n")
        f.flush()
        if i < n - 1: time.sleep(gap)
