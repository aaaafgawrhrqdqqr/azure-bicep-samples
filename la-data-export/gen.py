# 指定した回の番号を Message に入れたテスト用のログを作る（引数：回の番号、件数）
import json, sys, datetime
b, n = int(sys.argv[1]), int(sys.argv[2]); now = datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
lv = ['Info', 'Info', 'Warning', 'Error']
print(json.dumps([{'TimeGenerated': now, 'Level': lv[i % 4], 'Message': f'batch {b} row {i}', 'Payload': 'x' * 100} for i in range(n)]))
