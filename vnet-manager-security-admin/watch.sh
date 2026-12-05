#!/usr/bin/env bash
# ④ vm-vnm-a から vm-vnm-b（10.52.1.4）の 80 番へ 2 秒ごとに curl し、結果が変わった時刻（UTC）だけ表示する
#    使い方：./watch.sh 600   （秒。実行コマンドは終わるまで結果を返さない）
set -e; . ./env.sh
DUR=${1:-300}
az vm run-command invoke -g "$RG" -n vm-vnm-a --command-id RunShellScript --scripts "
end=\$((\$(date +%s)+$DUR)); prev=x
while [ \$(date +%s) -lt \$end ]; do
  c=\$(curl -s -o /dev/null -w '%{http_code}' -m 2 http://10.52.1.4/ || true)
  [ \"\$c\" != \"\$prev\" ] && echo \"\$(date -u +%T)Z \$c\" && prev=\$c
  sleep 2
done; echo \"end \$(date -u +%T)Z\"" --query "value[0].message" -o tsv
