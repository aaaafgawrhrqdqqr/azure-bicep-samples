# -*- coding: utf-8 -*-
"""日本語と英語のトークン数を tiktoken とAPIの usage で比べる。
環境変数 AOAI_NAME / AOAI_RG（キーは az で取得し、表示しない）。"""
import json, os, subprocess, sys, time
import tiktoken
from openai import OpenAI

name = os.environ["AOAI_NAME"]
rg = os.environ.get("AOAI_RG", "rg-tok-demo")
key = subprocess.run(["az", "cognitiveservices", "account", "keys", "list", "-n", name, "-g", rg,
                      "--query", "key1", "-o", "tsv"], capture_output=True, text=True, shell=True).stdout.strip()
client = OpenAI(base_url=f"https://{name}.openai.azure.com/openai/v1/", api_key=key)
o200 = tiktoken.get_encoding("o200k_base")
cl100 = tiktoken.get_encoding("cl100k_base")
out = {}

pairs = [
    ("ja", "仮想マシンのディスクを暗号化する方法を教えてください。"),
    ("en", "Please tell me how to encrypt the disks of a virtual machine."),
    ("ja2", "ストレージ アカウントのキーを定期的にローテーションし、アクセスはマネージド ID に切り替える。"),
    ("en2", "Rotate the storage account keys regularly and switch access to managed identities."),
    ("hira", "あいうえおかきくけこさしすせそ"),
    ("kanji", "東京都千代田区丸の内一丁目"),
    ("kata", "サブスクリプション"),
    ("hankaku", "ｻﾌﾞｽｸﾘﾌﾟｼｮﾝ"),
    ("zenkaku", "ＡＢＣ１２３"),
    ("ascii", "ABC123"),
    ("emoji", "🍣🍜🍙"),
]

def chat(model, text, **kw):
    r = client.chat.completions.create(model=model, messages=[{"role": "user", "content": text}], **kw)
    return r

# 1) 1回目：ローカルの数と、max_completion_tokens=1 で送ったときの prompt_tokens
rows = []
for k, t in pairs:
    r = chat("gpt-4.1-mini", t, max_completion_tokens=1)
    rows.append({"key": k, "text": t, "chars": len(t), "o200k": len(o200.encode(t)), "cl100k": len(cl100.encode(t)),
                 "prompt_tokens": r.usage.prompt_tokens})
    time.sleep(1)
out["counts"] = rows

# 2) メッセージの固定分：system を足すと何トークン増えるか
r1 = client.chat.completions.create(model="gpt-4.1-mini", max_completion_tokens=1,
        messages=[{"role": "system", "content": "日本語で答える。"}, {"role": "user", "content": pairs[0][1]}])
out["with_system"] = {"prompt_tokens": r1.usage.prompt_tokens, "system_o200k": len(o200.encode("日本語で答える。"))}

# 3) 出力：同じ質問を日本語と英語で、答えの文字数と completion_tokens
ans = []
for k, t in [("ja", "Azureの可用性ゾーンを3文で説明してください。"), ("en", "Explain Azure availability zones in three sentences.")]:
    r = chat("gpt-4.1-mini", t, max_completion_tokens=300, temperature=0)
    c = r.choices[0].message.content
    ans.append({"key": k, "answer_chars": len(c), "completion_tokens": r.usage.completion_tokens,
                "local_o200k": len(o200.encode(c)), "finish": r.choices[0].finish_reason, "answer": c})
out["answers"] = ans

# 4) 推論モデル：reasoning_tokens と、上限が小さいと答えが空になる例
rs = []
q = "1から100までの整数のうち、3でも5でも割り切れない数はいくつか。数だけ答えて。"
for eff, mx in [("minimal", 2000), ("low", 2000), ("high", 4000), ("high", 50)]:
    r = chat("gpt-5-mini", q, max_completion_tokens=mx, reasoning_effort=eff)
    d = r.usage.completion_tokens_details
    rs.append({"effort": eff, "max": mx, "prompt": r.usage.prompt_tokens, "completion": r.usage.completion_tokens,
               "reasoning": d.reasoning_tokens if d else None, "content": r.choices[0].message.content,
               "finish": r.choices[0].finish_reason})
    time.sleep(1)
out["reasoning"] = rs

# 5) キャッシュ：1,024 トークンを超える同じ先頭を2回
longsys = ("あなたはAzureのサポート担当である。" + "回答は手順を番号つきで書き、公式ドキュメントの名前を最後に添える。" * 60)
cs = []
for i in range(3):
    r = client.chat.completions.create(model="gpt-4.1-mini", max_completion_tokens=1,
            messages=[{"role": "system", "content": longsys}, {"role": "user", "content": f"質問{i}: VMを止めたい"}])
    d = r.usage.prompt_tokens_details
    cs.append({"try": i + 1, "prompt": r.usage.prompt_tokens, "cached": d.cached_tokens if d else None})
    time.sleep(3)
out["cache"] = {"system_o200k": len(o200.encode(longsys)), "rows": cs}

json.dump(out, open(sys.argv[1] if len(sys.argv) > 1 else "result.json", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print(json.dumps(out, ensure_ascii=False, indent=1))
