#!/bin/sh
set -e
cat > /tmp/akdtest.c <<'EOF'
#include <stdio.h>
__attribute__((constructor)) static void init(void){FILE*f=fopen("/tmp/akd_injected.txt","w");if(f){fputs("ok\n",f);fclose(f);}}
EOF
clang -dynamiclib -o /tmp/akdtest.dylib /tmp/akdtest.c
sudo launchctl debug system/com.apple.akd --environment DYLD_INSERT_LIBRARIES=/tmp/akdtest.dylib
sudo launchctl kickstart -k system/com.apple.akd
sleep 2
ls -l /tmp/akd_injected.txt && cat /tmp/akd_injected.txt
