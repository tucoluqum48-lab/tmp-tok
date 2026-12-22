#!/bin/sh
set -e
cat > /tmp/akdprobe.m <<'EOF'
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <string.h>
static FILE *g;
static void dumpClass(Class c) {
    const char *name = class_getName(c);
    unsigned int n = 0;
    Method *ms = class_copyMethodList(c, &n);
    fprintf(g, "CLASS %s (%u)\n", name, n);
    for (unsigned i = 0; i < n; i++)
        fprintf(g, "   - %s  %s\n", sel_getName(method_getName(ms[i])), method_getTypeEncoding(ms[i]));
    if (ms) free(ms);
}
__attribute__((constructor)) static void probe(void) {
    g = fopen("/tmp/akd_anisette_probe.txt", "w");
    if (!g) return;
    int count = objc_getClassList(NULL, 0);
    Class *all = (Class *)malloc(sizeof(Class) * count);
    count = objc_getClassList(all, count);
    for (int i = 0; i < count; i++) {
        const char *n = class_getName(all[i]);
        if (!n) continue;
        if (strcasestr(n, "anisette") || strstr(n, "AKDevice"))
            dumpClass(all[i]);
    }
    fclose(g);
}
EOF
clang -dynamiclib -framework Foundation -o /tmp/akdprobe.dylib /tmp/akdprobe.m
sudo launchctl debug system/com.apple.akd --environment DYLD_INSERT_LIBRARIES=/tmp/akdprobe.dylib
sudo launchctl kickstart -k system/com.apple.akd
sleep 2
ls -l /tmp/akd_anisette_probe.txt
head -80 /tmp/akd_anisette_probe.txt
