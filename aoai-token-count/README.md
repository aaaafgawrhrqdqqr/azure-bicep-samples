# Azure OpenAIのトークン数（日本語と英語）

記事：Azure OpenAIのトークン数とは｜日本語の数え方と料金の目安（たいやきまんの技術備忘録）

日本語と英語の文を、tiktoken（o200k_base・cl100k_base）で数えた値と、Azure OpenAIの応答の`usage`を比べる。

## 用意するもの
- Foundry（AIServices）のリソースと、2つのデプロイ（名前はモデル名と同じにする）
  - gpt-4.1-mini（2025-04-14、GlobalStandard）
  - gpt-5-mini（2025-08-07、GlobalStandard）
- Python 3.10以降、`pip install openai tiktoken`
- Azure CLIでサインイン済み（キーはスクリプトの中で`az`から取り、表示しない）

## 手順
```powershell
az group create -n rg-tok-demo -l japaneast --tags expires=<日付>
az cognitiveservices account create -n <名前> -g rg-tok-demo -l japaneast --kind AIServices --sku S0 --custom-domain <名前> --yes
az cognitiveservices account deployment create -n <名前> -g rg-tok-demo --deployment-name gpt-4.1-mini --model-name gpt-4.1-mini --model-version 2025-04-14 --model-format OpenAI --sku-name GlobalStandard --sku-capacity 10
az cognitiveservices account deployment create -n <名前> -g rg-tok-demo --deployment-name gpt-5-mini --model-name gpt-5-mini --model-version 2025-08-07 --model-format OpenAI --sku-name GlobalStandard --sku-capacity 10

$env:AOAI_NAME = '<名前>'; $env:AOAI_RG = 'rg-tok-demo'
python -X utf8 run.py result.json      # 文字数・o200k・cl100k・prompt_tokens、出力、推論、キャッシュ
python -X utf8 compare-formula.py      # 公式のコードの数え方とprompt_tokens（両モデル）
```

## 片付け
```powershell
az group delete -n rg-tok-demo --yes
az cognitiveservices account purge -n <名前> -g rg-tok-demo -l japaneast
```
