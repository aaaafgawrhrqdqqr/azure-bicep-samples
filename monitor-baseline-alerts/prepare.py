"""AMBA（ALZ パターン）のリポジトリから Storage と Key Management のポリシー定義とイニシアティブを取り出し、
サブスクリプションに作れる形（ARM テンプレートのエスケープ "[[" を "[" に戻す）で out/ に書き出す。
使い方: python prepare.py <AMBA のリリース タグ（例 2026-10-16）>
"""
import json, os, sys, urllib.request

tag = sys.argv[1] if len(sys.argv) > 1 else '2026-10-16'
base = f'https://raw.githubusercontent.com/Azure/azure-monitor-baseline-alerts/{tag}/patterns/alz'
os.makedirs('out', exist_ok=True)

def get(path):
    with urllib.request.urlopen(f'{base}/{path}') as r:
        return json.loads(r.read().decode('utf-8'))

def unescape(o):
    # ARM テンプレートの中の "[[...]" は、ポリシーとしては "[...]" になる
    if isinstance(o, str):
        return o[1:] if o.startswith('[[') else o
    if isinstance(o, list):
        return [unescape(v) for v in o]
    if isinstance(o, dict):
        return {k: unescape(v) for k, v in o.items()}
    return o

for area in ['Storage', 'KeyManagement']:
    tpl = get(f'policyDefinitions/policies-{area}.json')
    for k, v in tpl['variables'].items():
        if not k.startswith('$fxv'):
            continue
        p = json.loads(v)
        if p.get('type') != 'Microsoft.Authorization/policyDefinitions':
            continue
        props = unescape(p['properties'])
        json.dump({'name': p['name'], 'properties': props},
                  open(f"out/def-{p['name']}.json", 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        print('definition', p['name'], props['parameters'].get('effect', {}).get('defaultValue'))
    s = get(f'policySetDefinitions/Deploy-{area}-Alerts.json')
    props = unescape(s['properties'])
    for r in props['policyDefinitions']:
        # 管理グループ contoso の ID を、定義名だけにしておく（作るときにサブスクリプションの ID に置き換える）
        r['policyDefinitionId'] = r['policyDefinitionId'].split('/')[-1]
    json.dump({'name': s['name'], 'properties': props},
              open(f"out/set-{s['name']}.json", 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print('initiative', s['name'], len(props['policyDefinitions']))
