# 1 つのアプリに同時 N 本で一定時間かけ続け、秒ごとの応答数と起動 ID（インスタンス）の数を記録する
# 使い方: python load.py <flex|ready|cons> <同時数> <秒> <関数の待ち ms>
import sys, time, json, urllib.request, threading, collections, datetime
HOSTS = json.load(open("hosts.json"))
k, conc, dur, ms = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4])
url = f"https://{HOSTS[k]}/api/hello?ms={ms}"
start = time.time(); stop = start + dur
rows = []; lock = threading.Lock()
def worker():
    while time.time() < stop:
        t0 = time.time()
        try:
            with urllib.request.urlopen(url, timeout=60) as r:
                b = json.loads(r.read()); st = r.status
        except Exception as e:
            b, st = {}, str(e)[:30]
        with lock: rows.append((t0 - start, time.time() - t0, st, b.get("inst"), b.get("boot")))
ts = [threading.Thread(target=worker) for _ in range(conc)]
[t.start() for t in ts]; [t.join() for t in ts]
out = open(f"load-{k}.log", "w", encoding="utf-8")
def p(s): print(s); out.write(s + "\n")
p(f"# {datetime.datetime.now():%Y-%m-%d %H:%M} {k} conc={conc} dur={dur}s ms={ms} total={len(rows)}")
seen = set(); first = {}
for sec in range(0, dur + 60, 5):
    win = [r for r in rows if sec <= r[0] < sec + 5]
    if not win: continue
    ok = [r for r in win if r[2] == 200]
    bs = set(r[3] for r in ok)
    for b in bs:
        if b not in first: first[b] = sec
    lat = sorted(r[1] for r in ok)
    p(f"{sec:3d}-{sec+5:3d}s req={len(win):4d} ok={len(ok):4d} inst={len(bs):3d} cum={len(first):3d} p50={lat[len(lat)//2]*1000 if lat else 0:6.0f}ms max={lat[-1]*1000 if lat else 0:6.0f}ms errs={collections.Counter(r[2] for r in win if r[2]!=200).most_common(2)}")
p(f"boots(processes) total={len(set(r[4] for r in rows if r[2]==200))}")
p(f"instances total={len(first)} ok={sum(1 for r in rows if r[2]==200)} err={sum(1 for r in rows if r[2]!=200)}")
