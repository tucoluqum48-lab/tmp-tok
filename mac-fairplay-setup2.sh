#!/bin/sh
set -x
cd "$HOME" || exit 1
python3 - <<'PY'
import urllib.request, os, time, sys
items = [
  ("https://codeload.github.com/GIT-LINCC/nx789j-hakios-ios26/tar.gz/refs/heads/main", "/tmp/nx.tgz"),
  ("https://codeload.github.com/tucoluqum48-lab/iDroid/tar.gz/refs/heads/merge-ultra-build", "/tmp/idroid.tgz"),
  ("https://github.com/xybp888/iOS-SDKs/releases/download/iOS27.2-SDKs/iPhoneOS27.2.sdk.zip", "/tmp/iPhoneOS27.2.sdk.zip"),
]
for url, dst in items:
    if os.path.exists(dst) and os.path.getsize(dst) > 100000:
        print("have", dst); continue
    ok = False
    for attempt in range(1, 7):
        try:
            with urllib.request.urlopen(url, timeout=120) as r, open(dst + ".part", "wb") as f:
                while True:
                    b = r.read(1024*256)
                    if not b: break
                    f.write(b)
            os.rename(dst + ".part", dst)
            ok = True
            print("ok", dst, os.path.getsize(dst), flush=True)
            break
        except Exception as e:
            print("attempt", attempt, "failed:", e, flush=True)
            try: os.remove(dst + ".part")
            except Exception: pass
            time.sleep(3)
    if not ok:
        print("FAILED", url); sys.exit(1)
PY
rm -rf "$HOME/nx789j-hakios-ios26" "$HOME/idroid"
tar xzf /tmp/nx.tgz -C "$HOME" && mv "$HOME/nx789j-hakios-ios26-main" "$HOME/nx789j-hakios-ios26"
mkdir -p "$HOME/idroid" && tar xzf /tmp/idroid.tgz -C "$HOME/idroid" --strip-components=1
mkdir -p /tmp/sdks && unzip -q -o /tmp/iPhoneOS27.2.sdk.zip -d /tmp/sdks && chmod -R u+w /tmp/sdks
cd "$HOME/idroid" && sh ./scripts/fairplay-relay-prepare.sh --timeout 600
