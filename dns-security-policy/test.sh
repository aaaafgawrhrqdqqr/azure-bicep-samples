export MSYS_NO_PATHCONV=1
# VM の中から Azure の DNS（168.63.129.16）に直接問い合わせる（OS のキャッシュを通さない）
RG=rg-ds-demo
az vm run-command invoke -g $RG -n vm-ds --command-id RunShellScript --query "value[0].message" -o tsv --scripts '
for n in www.example.com example.com example.net example.org app.ds.internal secret.ds.internal alias.ds.internal; do
  echo "== $n"; dig @168.63.129.16 $n +noall +comments +answer | grep -E "status|IN"
done'
