export MSYS_NO_PATHCONV=1
# 引数の名前を 5 秒ごとに問い合わせ、応答が変わったら時刻（UTC）を表示して止まる（最大 15 分）
# ルールを変える直前に別のターミナルで動かし、変更が効くまでの時間を測る。例：bash watch.sh example.com
RG=rg-ds-demo
NAME=${1:-example.com}
az vm run-command invoke -g $RG -n vm-ds --command-id RunShellScript --query "value[0].message" -o tsv --scripts "
first=\$(dig @168.63.129.16 $NAME +short | sort | tr '\n' ' '); echo \"\$(date -u +%H:%M:%S) start: \$first\"
for i in \$(seq 1 180); do
  sleep 5
  cur=\$(dig @168.63.129.16 $NAME +short | sort | tr '\n' ' ')
  if [ \"\$cur\" != \"\$first\" ]; then echo \"\$(date -u +%H:%M:%S) changed: \$cur\"; break; fi
done"
