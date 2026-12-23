#!/bin/sh
set -x
cd "$HOME" || exit 1
if [ ! -d "$HOME/nx789j-hakios-ios26" ]; then
  ok=0
  for i in 1 2 3 4; do
    curl -L --retry 3 -m 1800 -o /tmp/nx.tgz https://codeload.github.com/GIT-LINCC/nx789j-hakios-ios26/tar.gz/refs/heads/main && tar xzf /tmp/nx.tgz -C "$HOME" && mv "$HOME/nx789j-hakios-ios26-main" "$HOME/nx789j-hakios-ios26" && ok=1 && break
    sleep 2
  done
  [ "$ok" = 1 ] || { echo NX789J_DOWNLOAD_FAILED; exit 1; }
fi
if [ ! -d "$HOME/idroid" ]; then
  ok=0
  for i in 1 2 3 4; do
    curl -L --retry 3 -m 900 -o /tmp/idroid.tgz https://codeload.github.com/tucoluqum48-lab/iDroid/tar.gz/refs/heads/merge-ultra-build && mkdir -p "$HOME/idroid" && tar xzf /tmp/idroid.tgz -C "$HOME/idroid" --strip-components=1 && ok=1 && break
    sleep 2
  done
  [ "$ok" = 1 ] || { echo IDROID_DOWNLOAD_FAILED; exit 1; }
fi
if [ ! -d /tmp/sdks/iPhoneOS27.2.sdk ] && [ ! -f /tmp/iPhoneOS27.2.sdk.zip ]; then
  curl -L -m 900 "https://github.com/xybp888/iOS-SDKs/releases/download/iOS27.2-SDKs/iPhoneOS27.2.sdk.zip" -o /tmp/iPhoneOS27.2.sdk.zip
  mkdir -p /tmp/sdks
  unzip -q -o /tmp/iPhoneOS27.2.sdk.zip -d /tmp/sdks
fi
if [ ! -d /tmp/sdks/iPhoneOS27.2.sdk ] && [ -f /tmp/iPhoneOS27.2.sdk.zip ]; then
  mkdir -p /tmp/sdks
  unzip -q -o /tmp/iPhoneOS27.2.sdk.zip -d /tmp/sdks
fi
chmod -R u+w /tmp/sdks 2>/dev/null
cd "$HOME/idroid" || exit 1
sh ./scripts/fairplay-relay-prepare.sh --timeout 600
