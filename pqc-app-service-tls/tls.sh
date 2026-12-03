# TLS 1.3 で、ハイブリッド（X25519MLKEM768）と古典（X25519）のそれぞれを提示して、交渉されたグループを見る
H=${1:?ホスト名を引数に入れる}
for g in X25519MLKEM768 X25519 "X25519MLKEM768:X25519"; do
  echo "== 提示：$g"
  echo | openssl s_client -connect "$H:443" -servername "$H" -tls1_3 -groups "$g" 2>/dev/null | grep -E "Negotiated TLS1.3 group|Server Temp Key|Protocol *:|New, TLS"
done
