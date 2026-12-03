IP=$(az network public-ip show -g rg-wafi-demo -n agw-wafi-ip --query ipAddress -o tsv)
for i in $(seq 1 ${1:-20}); do
  for u in "/" "/login/" "/?id=1%27%20OR%20%271%27=%271" "/login/?q=%3Cscript%3Ealert(1)%3C/script%3E" "/?file=../../etc/passwd"; do
    echo "$(date +%T) $(curl -s -o /dev/null -m 10 -w '%{http_code}' "http://$IP$u") $u"
  done
  sleep 20
done
