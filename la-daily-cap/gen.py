# 回の番号を Message に入れた 400 件（2 つ目の引数で件数を変える）（1 件 約 2 KB）を作る
import json, sys, datetime
b = int(sys.argv[1]); now = datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
print(json.dumps([{'TimeGenerated': now, 'Level': 'Info', 'Message': f'batch {b} row {i}', 'Payload': 'x' * 2000} for i in range(int(sys.argv[2]) if len(sys.argv) > 2 else 400)]))
