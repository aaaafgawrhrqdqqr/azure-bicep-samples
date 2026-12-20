"""SASとEntra認証で送受信を試す。
例: python sas_test.py <リソースグループ> <名前空間> sas|entra"""
import sys
from common import *

if sys.argv[3] == 'sas':
    with ThreadPoolExecutor(2) as ex: s, l = ex.map(keys, ['send-only', 'listen-only'])
    print(run('send-onlyで送信', lambda: send(cs(s))))
    sk, lk = s['primaryKey'], l['primaryKey']
    jobs = [('send-onlyで受信', lambda: recv(cs(s))), ('listen-onlyで送信', lambda: send(cs(l))),
            ('listen-onlyで受信', lambda: recv(cs(l))),
            ('期限切れのトークンで送信', lambda: send(tok(sas_token('send-only', sk, -60)))),
            ('期限内のトークンで送信', lambda: send(tok(sas_token('send-only', sk, 300)))),
            ('キーが違うトークンで送信', lambda: send(tok(sas_token('send-only', lk, 300))))]
else:
    jobs = [('Entraで送信', lambda: send(entra())), ('Entraで受信', lambda: recv(entra()))]
with ThreadPoolExecutor(6) as ex:
    for r in ex.map(lambda j: run(*j), jobs): print(r)
