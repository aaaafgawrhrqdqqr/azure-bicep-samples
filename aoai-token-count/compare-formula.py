# -*- coding: utf-8 -*-
import os, subprocess, json, tiktoken
from openai import OpenAI
key = subprocess.run("az cognitiveservices account keys list -n " + os.environ["AOAI_NAME"] + " -g " + os.environ.get("AOAI_RG", "rg-tok-demo") + " --query key1 -o tsv", capture_output=True, text=True, shell=True).stdout.strip()
c = OpenAI(base_url="https://" + os.environ["AOAI_NAME"] + ".openai.azure.com/openai/v1/", api_key=key)
e = tiktoken.get_encoding("o200k_base")
res = []
for msgs in [[{"role":"user","content":"サブスクリプション"}],
             [{"role":"user","content":"Please tell me how to encrypt the disks of a virtual machine."}],
             [{"role":"system","content":"日本語で答える。"},{"role":"user","content":"仮想マシンのディスクを暗号化する方法を教えてください。"}]]:
    local = sum(3 + sum(len(e.encode(v)) for v in m.values()) for m in msgs) + 3
    row = {"local_formula": local}
    for model in ["gpt-4.1-mini", "gpt-5-mini"]:
        kw = {"max_completion_tokens": 16} if model == "gpt-4.1-mini" else {"max_completion_tokens": 200, "reasoning_effort": "minimal"}
        r = c.chat.completions.create(model=model, messages=msgs, **kw)
        row[model] = r.usage.prompt_tokens
    # Responses API
    r = c.responses.create(model="gpt-4.1-mini", input=msgs, max_output_tokens=16)
    row["responses_4.1"] = r.usage.input_tokens
    res.append(row)
print(json.dumps(res, ensure_ascii=False))
json.dump(res, open("result5.json","w",encoding="utf-8"), ensure_ascii=False)
