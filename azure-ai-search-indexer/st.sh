. ./env.sh
# 状態の要点：最上位の status と、実行履歴（新しい順）の status・件数・メッセージ
rest GET /indexers/ix-idxr/status | head -1 | python -X utf8 -c "
import json,sys
s=json.loads(sys.stdin.read());print('indexer.status =',s['status'])
for h in s.get('executionHistory',[])[:${1:-3}]:
  print(' ',h['status'],'processed=%s failed=%s'%(h.get('itemsProcessed'),h.get('itemsFailed')),h['startTime'][11:19],(h.get('errorMessage') or '')[:110],[ (e.get('key','')[-12:],e['errorMessage'][:90]) for e in h.get('errors',[])][:2])"
