# TLS 1.3 でグループを 1 つずつ提示し、つながったか（交渉されたグループ、または一時鍵）とアラートを表示する
H=${1:?ホスト名を引数に入れる}
for g in X25519MLKEM768 SecP256r1MLKEM768 SecP384r1MLKEM1024 P-256 P-384 P-521 X25519; do
  r=$(echo | openssl s_client -connect "$H:443" -servername "$H" -tls1_3 -groups "$g" 2>&1)
  printf "%-20s %s %s %s\n" "$g" "$(echo "$r" | grep -o 'Negotiated TLS1.3 group: [A-Za-z0-9]*' | head -1)" "$(echo "$r" | grep -o 'Peer Temp Key: [^,]*, [a-z0-9]*' | head -1)" "$(echo "$r" | grep -o 'alert [a-z ]*' | head -1)"
done
