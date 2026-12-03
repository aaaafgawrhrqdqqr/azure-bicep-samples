for i in $(seq 1 20); do r=$(bash send.sh); echo "$(date +%T) $r"; [ "$r" = "204" ] && break; sleep 30; done
