# グループと TLS バージョンの組み合わせごとに、交渉されたグループ・プロトコル・アラートを 1 行で表示する
H=${1:?ホスト名を引数に入れる}
t(){ r=$(echo | openssl s_client -connect "$H:443" -servername "$H" "$@" 2>&1); printf "%-40s %s | %s | %s\n" "$*" "$(echo "$r" | grep -o 'Negotiated TLS1.3 group: .*' | head -1)" "$(echo "$r" | grep -o 'Protocol: .*' | head -1)" "$(echo "$r" | grep -o 'alert [a-z ]*' | head -1)"; }
t -tls1_3 -groups X25519; t -tls1_3 -groups P-256; t -tls1_3 -groups P-384; t -tls1_3; t -groups X25519; t -tls1_2; t
