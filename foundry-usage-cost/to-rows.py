import json, sys
rows = []
for f in sys.argv[1:]:
    for m in json.load(open(f, encoding='utf-8'))['value']:
        name = m['name']['value']
        for ts in m['timeseries']:
            md = {x['name']['value']: x['value'] for x in ts['metadatavalues']}
            for d in ts['data']:
                if d.get('total'):
                    rows.append({'TimeGenerated': d['timeStamp'], 'Deployment': md.get('modeldeploymentname', ''),
                                 'MetricName': name, 'StatusCode': md.get('statuscode', ''), 'Total': d['total']})
print(json.dumps(rows))
