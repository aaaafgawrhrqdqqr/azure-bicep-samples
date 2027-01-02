RG=rg-idxr-demo; LOC=japaneast; ST=stidxr0102; SS=idxr-demo-0102; API=2026-10-01; PAPI=2026-11-01-preview
SCR="./tmp"; mkdir -p "$SCR"
key() { az search admin-key show -g $RG --service-name $SS --query primaryKey -o tsv | tr -d '\r'; }
# REST を呼ぶ（キーは表示しない）。使い方: rest METHOD PATH [BODYFILE] [APIVER]
rest() { local k; k=$(key); curl -s -X $1 "https://$SS.search.windows.net$2?api-version=${4:-$API}" -H "api-key: $k" -H "Content-Type: application/json" $([ -n "$3" ] && echo "--data-binary @$3" || echo "-H Content-Length:0") -w "\nHTTP %{http_code}\n"; }
