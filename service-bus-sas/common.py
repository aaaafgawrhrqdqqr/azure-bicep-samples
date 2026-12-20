"""共通の部品。キーと接続文字列は画面に出さない。"""
import base64, hashlib, hmac, json, subprocess, sys, time, urllib.parse
from concurrent.futures import ThreadPoolExecutor
from azure.core.credentials import AzureSasCredential
from azure.identity import AzureCliCredential
from azure.servicebus import ServiceBusClient, ServiceBusMessage

RG, NS = sys.argv[1:3]
HOST, Q = f'{NS}.servicebus.windows.net', 'orders'

def keys(rule):
    r = subprocess.run(f'az servicebus queue authorization-rule keys list -g {RG} --namespace-name {NS} '
                       f'--queue-name {Q} -n {rule} -o json', shell=True, capture_output=True, text=True, check=True)
    return json.loads(r.stdout)

def sas_token(rule, key, ttl):
    uri = urllib.parse.quote_plus(f'sb://{HOST}/{Q}')
    exp = str(int(time.time() + ttl))
    sig = base64.b64encode(hmac.new(key.encode(), f'{uri}\n{exp}'.encode(), hashlib.sha256).digest())
    return f'SharedAccessSignature sr={uri}&sig={urllib.parse.quote_plus(sig)}&se={exp}&skn={rule}'

def send(c):
    with c, c.get_queue_sender(Q) as s: s.send_messages(ServiceBusMessage('order-1'))
    return 'OK 送信できた'

def recv(c):
    with c, c.get_queue_receiver(Q, max_wait_time=5) as r:
        m = r.receive_messages(max_message_count=1, max_wait_time=5)
        for x in m: r.complete_message(x)
    return f'OK 受信できた（{len(m)}件）'

def run(name, f):
    t = time.time()
    try: res = f()
    except Exception as e: res = f'NG {type(e).__name__}: {str(e)[:420]}'
    return f'[{name}] {time.time()-t:.1f}秒\n   {res}'

def cs(k): return ServiceBusClient.from_connection_string(k['primaryConnectionString'], retry_total=0)
def tok(t): return ServiceBusClient(HOST, AzureSasCredential(t), retry_total=0)
def entra(): return ServiceBusClient(HOST, AzureCliCredential(process_timeout=40), retry_total=0)
