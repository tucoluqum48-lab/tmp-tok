#!/bin/sh
set -e
cat > /tmp/anispy4.m <<'EOF'
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <string.h>

static NSMutableDictionary *g_orig;
static void logmsg(NSString *s) {
    FILE *f = fopen("/tmp/anispy4.log", "a");
    if (f) { fprintf(f, "%s\n", [s UTF8String]); fclose(f); }
}
static void *origFor(SEL c) {
    NSString *k = [NSString stringWithUTF8String:sel_getName(c)];
    NSValue *v = [g_orig objectForKey:k];
    return v ? [v pointerValue] : NULL;
}
static unsigned long h0(id s, SEL c) { logmsg([NSString stringWithFormat:@"CALL %s %s", object_getClassName((id)s), sel_getName(c)]); void *p = origFor(c); if (!p) return 0; return ((unsigned long(*)(id,SEL))p)(s,c); }
static unsigned long h1(id s, SEL c, unsigned long a1) { logmsg([NSString stringWithFormat:@"CALL %s %s", object_getClassName((id)s), sel_getName(c)]); void *p = origFor(c); if (!p) return 0; return ((unsigned long(*)(id,SEL,unsigned long))p)(s,c,a1); }
static unsigned long h2(id s, SEL c, unsigned long a1, unsigned long a2) { logmsg([NSString stringWithFormat:@"CALL %s %s", object_getClassName((id)s), sel_getName(c)]); void *p = origFor(c); if (!p) return 0; return ((unsigned long(*)(id,SEL,unsigned long,unsigned long))p)(s,c,a1,a2); }
static unsigned long h3(id s, SEL c, unsigned long a1, unsigned long a2, unsigned long a3) { logmsg([NSString stringWithFormat:@"CALL %s %s", object_getClassName((id)s), sel_getName(c)]); void *p = origFor(c); if (!p) return 0; return ((unsigned long(*)(id,SEL,unsigned long,unsigned long,unsigned long))p)(s,c,a1,a2,a3); }
static unsigned long h4(id s, SEL c, unsigned long a1, unsigned long a2, unsigned long a3, unsigned long a4) { logmsg([NSString stringWithFormat:@"CALL %s %s", object_getClassName((id)s), sel_getName(c)]); void *p = origFor(c); if (!p) return 0; return ((unsigned long(*)(id,SEL,unsigned long,unsigned long,unsigned long,unsigned long))p)(s,c,a1,a2,a3,a4); }
static unsigned long h5(id s, SEL c, unsigned long a1, unsigned long a2, unsigned long a3, unsigned long a4, unsigned long a5) { logmsg([NSString stringWithFormat:@"CALL %s %s", object_getClassName((id)s), sel_getName(c)]); void *p = origFor(c); if (!p) return 0; return ((unsigned long(*)(id,SEL,unsigned long,unsigned long,unsigned long,unsigned long,unsigned long))p)(s,c,a1,a2,a3,a4,a5); }
static unsigned long h6(id s, SEL c, unsigned long a1, unsigned long a2, unsigned long a3, unsigned long a4, unsigned long a5, unsigned long a6) { logmsg([NSString stringWithFormat:@"CALL %s %s", object_getClassName((id)s), sel_getName(c)]); void *p = origFor(c); if (!p) return 0; return ((unsigned long(*)(id,SEL,unsigned long,unsigned long,unsigned long,unsigned long,unsigned long,unsigned long))p)(s,c,a1,a2,a3,a4,a5,a6); }
static IMP stubFor(int n) {
    switch (n) { case 0: return (IMP)h0; case 1: return (IMP)h1; case 2: return (IMP)h2; case 3: return (IMP)h3; case 4: return (IMP)h4; case 5: return (IMP)h5; default: return (IMP)h6; }
}
static void hookList(Class c, int *total, int *skipped) {
    unsigned int mc = 0;
    Method *ms = class_copyMethodList(c, &mc);
    for (unsigned j = 0; j < mc; j++) {
        SEL sel = method_getName(ms[j]);
        const char *sn = sel_getName(sel);
        NSString *k = [NSString stringWithUTF8String:sn];
        if ([g_orig objectForKey:k]) continue;
        const char *enc = method_getTypeEncoding(ms[j]);
        int nargs = -1;
        @try { NSMethodSignature *sig = [NSMethodSignature signatureWithObjCTypes:enc]; nargs = (int)sig.numberOfArguments - 2; } @catch (id e) { nargs = -1; }
        if (nargs < 0 || nargs > 6) { (*skipped)++; continue; }
        IMP old = method_setImplementation(ms[j], stubFor(nargs));
        if (old) { g_orig[k] = [NSValue valueWithPointer:(void *)old]; (*total)++; }
    }
    if (ms) free(ms);
}
__attribute__((constructor)) static void spy4_init(void) {
    g_orig = [NSMutableDictionary dictionary];
    int count = objc_getClassList(NULL, 0);
    Class *all = (Class *)malloc(sizeof(Class) * count);
    count = objc_getClassList(all, count);
    int total = 0, skipped = 0;
    for (int i = 0; i < count; i++) {
        const char *cn = class_getName(all[i]);
        if (!cn) continue;
        if (!(strcasestr(cn, "anisette") || strcasestr(cn, "attestation") || strstr(cn, "BAA") || strstr(cn, "Absinthe"))) continue;
        hookList(all[i], &total, &skipped);
        hookList(object_getClass(all[i]), &total, &skipped);
    }
    logmsg([NSString stringWithFormat:@"spy4 init hooked=%d skipped=%d classes=%d", total, skipped, count]);
}
EOF
clang -dynamiclib -framework Foundation -o /tmp/anispy4.dylib /tmp/anispy4.m
sudo launchctl debug gui/501/com.apple.akd --environment DYLD_INSERT_LIBRARIES=/tmp/anispy4.dylib
sudo launchctl kickstart -k gui/501/com.apple.akd
sleep 2
tail -3 /tmp/anispy4.log
