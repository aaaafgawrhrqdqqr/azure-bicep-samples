"""ローカル認証を無効にして、新しい接続・つないだままの接続・Entraの成否が変わる時刻を出す。
例: python disable_test.py <リソースグループ> <名前空間>"""
import threading
from common import *

MAX = 105
t0 = time.time(); last = {}; 
def note(n, r):
    k = r[:90]
    if last.get(n) != k: last[n] = k; print(f'{time.time()-t0:5.0f}秒 {n}: {r[:330]}', flush=True)
def loop(n, f):
    while time.time()-t0 < MAX:
        try: f(); r = 'OK'
        except Exception as e: r = f'NG {type(e).__name__}: {e}'
        note(n, r)
        time.sleep(5)

k = keys('send-only')
c = cs(k); s = c.get_queue_sender(Q); s.__enter__()
jobs = [('SAS・新しい接続', lambda: send(cs(k))), ('SAS・つないだまま', lambda: s.send_messages(ServiceBusMessage('keep'))),
        ('Entra・新しい接続', lambda: send(entra()))]
ts = [threading.Thread(target=loop, args=j) for j in jobs]
[t.start() for t in ts]; time.sleep(8)
print(f'{time.time()-t0:5.0f}秒 無効化のコマンドを実行', flush=True)
r = subprocess.run(f'az servicebus namespace update -g {RG} -n {NS} --disable-local-auth true --query disableLocalAuth -o tsv', shell=True, capture_output=True, text=True)
print(f'{time.time()-t0:5.0f}秒 コマンド終了 disableLocalAuth={r.stdout.strip()} {r.stderr[:200]}', flush=True)
[t.join() for t in ts]
