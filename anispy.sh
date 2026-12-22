#!/bin/sh
set -e
cat > /tmp/anispy.m <<'EOF'
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>

static void logmsg(NSString *s) {
    FILE *f = fopen("/tmp/anispy.log", "a");
    if (f) { fprintf(f, "%s\n", [s UTF8String]); fclose(f); }
}

static IMP o1,o2,o3,o4,o5,o6,o7,o8,o9,o10,o11,o12;

static void h1(id s, SEL c, char a, id d, id b) { logmsg(@"SVC _fetch...device:completion:"); ((void(*)(id,SEL,char,id,id))o1)(s,c,a,d,b); }
static void h2(id s, SEL c, char a, id d, id b) { logmsg(@"SVC fetch...device:completion:"); ((void(*)(id,SEL,char,id,id))o2)(s,c,a,d,b); }
static id   h3(id s, SEL c, id d, char b) { logmsg(@"SVC anisetteDataForDevice:provisionIfNecessary:"); return ((id(*)(id,SEL,id,char))o3)(s,c,d,b); }
static void h4(id s, SEL c, id d, id e, id b) { logmsg(@"SVC legacyAnisetteDataForDSID:device:completion:"); ((void(*)(id,SEL,id,id,id))o4)(s,c,d,e,b); }
static void h5(id s, SEL c, id d, id b) { logmsg(@"SVC provisionAnisetteForDevice:completion:"); ((void(*)(id,SEL,id,id))o5)(s,c,d,b); }
static void h6(id s, SEL c, char a, id b) { logmsg(@"NATIVE fetch...withCompletion:"); ((void(*)(id,SEL,char,id))o6)(s,c,a,b); }
static void h7(id s, SEL c, id b) { logmsg(@"NATIVE provisionAnisetteWithCompletion:"); ((void(*)(id,SEL,id))o7)(s,c,b); }
static void h8(id s, SEL c, id d, id b) { logmsg(@"NATIVE legacyAnisetteDataForDSID:withCompletion:"); ((void(*)(id,SEL,id,id))o8)(s,c,d,b); }
static void h9(id s, SEL c, char a, id b) { logmsg(@"CLIENT fetch...withCompletion:"); ((void(*)(id,SEL,char,id))o9)(s,c,a,b); }
static void h10(id s, SEL c, id b) { logmsg(@"CLIENT provisionAnisetteWithCompletion:"); ((void(*)(id,SEL,id))o10)(s,c,b); }
static void h11(id s, SEL c, id d, id b) { logmsg(@"CLIENT legacyAnisetteDataForDSID:withCompletion:"); ((void(*)(id,SEL,id,id))o11)(s,c,d,b); }
static void h12(id s, SEL c) { logmsg(@"SVC resetDeviceIdentityWithCompletion:"); ((void(*)(id,SEL))o12)(s,c); }

static IMP sw(const char *cls, const char *sel, IMP imp) {
    Class c = objc_getClass(cls);
    if (!c) return NULL;
    Method m = class_getInstanceMethod(c, sel_registerName(sel));
    if (!m) return NULL;
    return method_setImplementation(m, imp);
}

__attribute__((constructor)) static void spy_init(void) {
    logmsg(@"spy init");
    o1 = sw("AKAnisetteProvisioningService", "_fetchAnisetteDataAndProvisionIfNecessary:device:completion:", (IMP)h1);
    o2 = sw("AKAnisetteProvisioningService", "fetchAnisetteDataAndProvisionIfNecessary:device:completion:", (IMP)h2);
    o3 = sw("AKAnisetteProvisioningService", "anisetteDataForDevice:provisionIfNecessary:", (IMP)h3);
    o4 = sw("AKAnisetteProvisioningService", "legacyAnisetteDataForDSID:device:completion:", (IMP)h4);
    o5 = sw("AKAnisetteProvisioningService", "provisionAnisetteForDevice:completion:", (IMP)h5);
    o6 = sw("AKNativeAnisetteService", "fetchAnisetteDataAndProvisionIfNecessary:withCompletion:", (IMP)h6);
    o7 = sw("AKNativeAnisetteService", "provisionAnisetteWithCompletion:", (IMP)h7);
    o8 = sw("AKNativeAnisetteService", "legacyAnisetteDataForDSID:withCompletion:", (IMP)h8);
    o9 = sw("AKClientAnisetteService", "fetchAnisetteDataAndProvisionIfNecessary:withCompletion:", (IMP)h9);
    o10 = sw("AKClientAnisetteService", "provisionAnisetteWithCompletion:", (IMP)h10);
    o11 = sw("AKClientAnisetteService", "legacyAnisetteDataForDSID:withCompletion:", (IMP)h11);
    logmsg([NSString stringWithFormat:@"swizzled %d%d%d%d%d%d%d%d%d%d%d",
        o1?1:0,o2?1:0,o3?1:0,o4?1:0,o5?1:0,o6?1:0,o7?1:0,o8?1:0,o9?1:0,o10?1:0,o11?1:0]);
}
EOF
clang -dynamiclib -framework Foundation -o /tmp/anispy.dylib /tmp/anispy.m
sudo launchctl debug system/com.apple.akd --environment DYLD_INSERT_LIBRARIES=/tmp/anispy.dylib
sudo launchctl kickstart -k system/com.apple.akd
sleep 2
tail -5 /tmp/anispy.log
