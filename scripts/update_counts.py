"""向 YouTube 查詢各合輯播放清單的影片數，寫入 counts.json。
播放清單代碼取自 index.html 裡的 "pl": "..."。金鑰由環境變數 YT_API_KEY 提供。"""
import json, os, re, sys, urllib.parse, urllib.request

BASE = os.environ.get("YT_API_BASE", "https://www.googleapis.com/youtube/v3")
KEY = os.environ.get("YT_API_KEY", "").strip()
if not KEY:
    sys.exit("找不到 YT_API_KEY：請到儲存庫 Settings → Secrets and variables → Actions 新增。")

html = open("index.html", encoding="utf-8").read()
ids = list(dict.fromkeys(re.findall(r'"pl":\s*"([^"]+)"', html)))
print(f"網站裡共有 {len(ids)} 個播放清單")

try:
    old = json.load(open("counts.json", encoding="utf-8"))
except Exception:
    old = {}

new = dict(old)
found = {}
for k in range(0, len(ids), 50):
    chunk = ids[k:k + 50]
    url = BASE + "/playlists?" + urllib.parse.urlencode(
        {"part": "contentDetails", "id": ",".join(chunk), "maxResults": 50, "key": KEY})
    try:
        with urllib.request.urlopen(url, timeout=30) as r:
            data = json.load(r)
    except urllib.error.HTTPError as e:
        sys.exit(f"YouTube 回應錯誤 {e.code}：{e.read().decode('utf-8', 'ignore')[:300]}")
    for it in data.get("items", []):
        found[it["id"]] = int(it["contentDetails"]["itemCount"])

missing = []
for pid in ids:
    if pid in found:
        if old.get(pid) != found[pid]:
            print(f"更新 {pid}: {old.get(pid)} → {found[pid]}")
        new[pid] = found[pid]
    else:
        missing.append(pid)
        print(f"::warning::查不到 {pid}（維持原數字 {old.get(pid)}）。可能是私人清單或代碼不完整。")

with open("counts.json", "w", encoding="utf-8") as f:
    json.dump(new, f, ensure_ascii=False, indent=1)
    f.write("\n")
print(f"完成：成功 {len(found)} 個，查不到 {len(missing)} 個")
