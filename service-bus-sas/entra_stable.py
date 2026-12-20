"""Entra認証の送信を約1分で45回試し、成否を並べる（o=成功、x=権限なし）。ロールの反映を見る。
例: python entra_stable.py <リソースグループ> <名前空間>"""
from common import *

t = AzureCliCredential(process_timeout=40).get_token('https://servicebus.azure.net/.default')
class C:
    def get_token(self, *a, **k): return t
    def get_token_info(self, *a, **k):
        from azure.core.credentials import AccessTokenInfo
        return AccessTokenInfo(t.token, t.expires_on)
def one(i):
    time.sleep(i * 1.2)
    try: send(ServiceBusClient(HOST, C(), retry_total=0)); return 'o'
    except Exception as e: return 'x' if 'claim(s)' in str(e) else '?'
with ThreadPoolExecutor(50) as ex: r = ''.join(ex.map(one, range(45)))
print(time.strftime('%H:%M:%S'), r, 'NG', r.count('x'), '/', len(r), '他', r.count('?'))
