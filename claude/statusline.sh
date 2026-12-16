#!/usr/bin/env bash
# Two-line status: model, effort, context and usage limits; account, prompt cache and cost.
python3 -c '
import sys, json, os, time

d = json.load(sys.stdin)
G, Y, R, DIM, OFF = "\033[32m", "\033[33m", "\033[31m", "\033[2m", "\033[0m"


def pct(value):
    color = G if value < 70 else Y if value < 90 else R
    return f"{color}{value:.0f}%{OFF}"


def clock(epoch, with_day=False):
    return time.strftime("%d/%m %H:%M" if with_day else "%H:%M", time.localtime(epoch))


model = (d.get("model") or {}).get("display_name") or "modelo --"
effort = (d.get("effort") or {}).get("level")
first = [f"{model} {effort}" if effort else model]
cw = d.get("context_window") or {}
if cw.get("used_percentage") is None:
    first.append("ctx --")
else:
    used = (cw.get("total_input_tokens") or 0) / 1000
    size = (cw.get("context_window_size") or 0) / 1000
    first.append("ctx " + pct(cw["used_percentage"]) + f" {DIM}({used:.0f}k/{size:.0f}k){OFF}")

limits = d.get("rate_limits") or {}
for key, label, with_day in (("five_hour", "sessão", False), ("seven_day", "semana", True)):
    window = limits.get(key) or {}
    if window.get("used_percentage") is None:
        first.append(f"{label} --")
        continue
    reset = window.get("resets_at")
    text = f"{label} " + pct(window["used_percentage"])
    first.append(text + (f" {DIM}(reinicia {clock(reset, with_day)}){OFF}" if reset else ""))

try:
    with open(os.path.expanduser("~/.claude.json")) as config:
        account = (json.load(config).get("oauthAccount") or {}).get("emailAddress") or ""
except (OSError, ValueError):
    account = ""
second = ["conta " + (account.split("@")[0] or "--")]

cache = d.get("prompt_cache") or {}
expires = cache.get("expires_at")
if not cache:
    second.append("cache --")
elif cache.get("warm") and expires and expires > time.time():
    second.append(f"cache {G}quente{OFF} {DIM}até {clock(expires)}{OFF}")
else:
    second.append(f"cache {Y}frio{OFF}")

cost = (d.get("cost") or {}).get("total_cost_usd")
second.append("custo --" if cost is None else f"custo US$ {cost:.2f}".replace(".", ","))

print(" · ".join(first))
print(" · ".join(second))
'
