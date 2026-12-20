"""HTTPSで送ったときの応答と、期限を過ぎたトークンをどこまで受け付けるかを見る。
例: python http_test.py <リソースグループ> <名前空間>"""
import urllib.request, urllib.error
from common import *

def post(name, token):
    q = urllib.request.Request(f'https://{HOST}/{Q}/messages', data=b'order', method='POST', headers={'Authorization': token})
    try: r = urllib.request.urlopen(q, timeout=15); print(f'[{name}] {r.status}')
    except urllib.error.HTTPError as e: print(f'[{name}] {e.code} {e.reason} | {e.read().decode(errors="replace")[:400]}')

with ThreadPoolExecutor(2) as ex: s, l = ex.map(keys, ['send-only', 'listen-only'])
sk, lk = s['primaryKey'], l['primaryKey']
post('期限内', sas_token('send-only', sk, 300))
post('キー違い', sas_token('send-only', lk, 300))
post('権限なし（listen-only）', sas_token('listen-only', lk, 300))
for x in [60, 240, 290, 310, 600]: post(f'期限を{x}秒過ぎ', sas_token('send-only', sk, -x))
