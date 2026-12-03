FDY_NAME=$(az cognitiveservices account list -g rg-mc-demo --query "[?starts_with(name,'fdy-mc-')].name | [0]" -o tsv)
EP=https://$FDY_NAME.openai.azure.com/openai/v1/chat/completions
KEY=$(az cognitiveservices account keys list -g rg-mc-demo -n $FDY_NAME --query key1 -o tsv)
for i in $(seq 1 ${1:-30}); do
  for t in team-a team-a team-a team-b team-b; do
    code=$(curl -s -o /dev/null -w '%{http_code}' -m 60 "$EP" -H "api-key: $KEY" -H "Content-Type: application/json" \
      -d "{\"model\":\"$t\",\"max_completion_tokens\":400,\"reasoning_effort\":\"minimal\",\"messages\":[{\"role\":\"user\",\"content\":\"Give me three short tips for Azure cost management.\"}]}")
    echo "$(date +%T) $t $code"
  done
  sleep 20
done
unset KEY
