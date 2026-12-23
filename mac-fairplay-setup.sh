#!/bin/sh
set -x
cd "$HOME" || exit 1
[ -d "$HOME/nx789j-hakios-ios26" ] || git clone --depth 1 https://github.com/GIT-LINCC/nx789j-hakios-ios26.git "$HOME/nx789j-hakios-ios26"
[ -d "$HOME/idroid" ] || git clone --depth 1 -b merge-ultra-build https://github.com/tucoluqum48-lab/iDroid.git "$HOME/idroid"
[ -f /tmp/iPhoneOS27.2.sdk.zip ] || curl -L "https://github.com/xybp888/iOS-SDKs/releases/download/iOS27.2-SDKs/iPhoneOS27.2.sdk.zip" -o /tmp/iPhoneOS27.2.sdk.zip
mkdir -p /tmp/sdks
unzip -q -o /tmp/iPhoneOS27.2.sdk.zip -d /tmp/sdks
chmod -R u+w /tmp/sdks
cd "$HOME/idroid" || exit 1
sh ./scripts/fairplay-relay-prepare.sh --timeout 600
