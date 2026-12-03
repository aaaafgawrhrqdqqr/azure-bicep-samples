SFX=$(date +%m%d%H%M)
az group create -n rg-mc-demo -l japaneast -o none
az cognitiveservices account create -g rg-mc-demo -n fdy-mc-$SFX -l japaneast --kind AIServices --sku S0 --custom-domain fdy-mc-$SFX --yes --query properties.provisioningState -o tsv
az cognitiveservices account deployment create -g rg-mc-demo -n fdy-mc-$SFX --deployment-name team-a --model-name gpt-5-mini --model-version 2025-08-07 --model-format OpenAI --sku-name GlobalStandard --sku-capacity 20 --query "{n:name,c:sku.capacity}" -o tsv
az cognitiveservices account deployment create -g rg-mc-demo -n fdy-mc-$SFX --deployment-name team-b --model-name gpt-5-mini --model-version 2025-08-07 --model-format OpenAI --sku-name GlobalStandard --sku-capacity 1 --query "{n:name,c:sku.capacity}" -o tsv
az monitor log-analytics workspace create -g rg-mc-demo -n law-mc -l japaneast --query provisioningState -o tsv
