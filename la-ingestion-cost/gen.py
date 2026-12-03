# テスト用のアプリ ログを 200 件ずつのファイルに分けて作る
import json, random, datetime
random.seed(1)
now = datetime.datetime.now(datetime.timezone.utc)
rows = []
for i in range(1000):
    r = random.random()
    lv = 'Debug' if r < 0.6 else ('Info' if r < 0.9 else 'Error')
    rows.append({'TimeGenerated': (now - datetime.timedelta(seconds=1000 - i)).strftime('%Y-%m-%dT%H:%M:%SZ'),
                 'Level': lv, 'Message': f'order {i} processed', 'Payload': 'x' * 400})
for k in range(5):
    json.dump(rows[k*200:(k+1)*200], open(f'rows{k}.json', 'w'))
print({lv: sum(1 for x in rows if x['Level'] == lv) for lv in ('Debug', 'Info', 'Error')})
