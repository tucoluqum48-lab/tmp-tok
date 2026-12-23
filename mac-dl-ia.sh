#!/bin/sh
python3 - <<'PY'
import os, urllib.request
url = "https://swcdn.apple.com/content/downloads/35/30/142-54123-A_L1FDSOKH17/4v632s6ip8ranyhu7hc09akv6d5239x9tq/InstallAssistant.pkg"
dst = "/tmp/InstallAssistant.pkg"
pos = os.path.getsize(dst) if os.path.exists(dst) else 0
hdr = {"Range": "bytes=%d-" % pos} if pos else {}
req = urllib.request.Request(url, headers=hdr)
r = urllib.request.urlopen(req, timeout=120)
if pos and getattr(r, "status", 200) != 206:
    pos = 0
total = int(r.headers.get("Content-Length") or 0) + pos
print("resume from", pos, "total", total, flush=True)
nxt = (pos // (256*1024*1024) + 1) * 256*1024*1024
with open(dst, "ab" if pos else "wb") as f:
    while True:
        chunk = r.read(1024 * 256)
        if not chunk:
            break
        f.write(chunk)
        pos += len(chunk)
        if pos >= nxt:
            print("progress", pos, "/", total, flush=True)
            nxt += 256*1024*1024
print("DONE", os.path.getsize(dst), flush=True)
PY
