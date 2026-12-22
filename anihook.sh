#!/bin/sh
set -e
cat > /tmp/anihook.m <<'EOF'
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <stdlib.h>

static void logmsg(NSString *s) {
    FILE *f = fopen("/tmp/anihook.log", "a");
    if (f) { fprintf(f, "%s\n", [s UTF8String]); fclose(f); }
}

static void hook_fetch(id self, SEL _cmd, char flag, id block) {
    (void)self; (void)_cmd; (void)flag;
    logmsg(@"hook_fetch called");
    id data = nil;
    @try {
        NSURL *u = [NSURL URLWithString:@"https://ani.sidestore.io/"];
        NSMutableURLRequest *req = [NSMutableURLRequest requestWithURL:u];
        [req setTimeoutInterval:15];
        [req setValue:@"akd/1.0 CFNetwork/808.1.4" forHTTPHeaderField:@"User-Agent"];
        __block NSData *resp = nil;
        dispatch_semaphore_t sem = dispatch_semaphore_create(0);
        NSURLSessionDataTask *t = [[NSURLSession sharedSession] dataTaskWithRequest:req
            completionHandler:^(NSData *d, NSURLResponse *r, NSError *e) {
                resp = d; dispatch_semaphore_signal(sem);
            }];
        [t resume];
        dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 20*NSEC_PER_SEC));
        NSDictionary *j = resp ? [NSJSONSerialization JSONObjectWithData:resp options:0 error:nil] : nil;
        logmsg([NSString stringWithFormat:@"json=%@", j]);
        NSString *md = j[@"X-Apple-I-MD"];
        NSString *mdm = j[@"X-Apple-I-MD-M"];
        NSString *ri = j[@"X-Apple-I-MD-RINFO"];
        NSData *mdData = md ? [[NSData alloc] initWithBase64EncodedString:md options:0] : nil;
        NSData *midData = mdm ? [[NSData alloc] initWithBase64EncodedString:mdm options:0] : nil;
        NSData *sig = (mdData && mdData.length >= 24) ? [mdData subdataWithRange:NSMakeRange(8, 16)] : nil;
        logmsg([NSString stringWithFormat:@"md.len=%lu mid.len=%lu sig.len=%lu ri=%@",
                (unsigned long)mdData.length, (unsigned long)midData.length, (unsigned long)sig.length, ri]);
        Class c = NSClassFromString(@"AKAnisetteData");
        id ad = c ? [[c alloc] init] : nil;
        if (ad && sig) [ad performSelector:NSSelectorFromString(@"setOneTimePassword:") withObject:sig];
        if (ad && midData) [ad performSelector:NSSelectorFromString(@"setMachineID:") withObject:midData];
        if (ad && ri) ((void(*)(id,SEL,unsigned long long))objc_msgSend)(ad, NSSelectorFromString(@"setRoutingInfo:"), strtoull([ri UTF8String], NULL, 10));
        data = ad;
    } @catch (NSException *ex) { logmsg([NSString stringWithFormat:@"exc %@", ex]); }
    id err = data ? nil : [NSError errorWithDomain:@"anihook" code:1 userInfo:nil];
    if (block) ((void (^)(id, id))block)(data, err);
}

__attribute__((constructor)) static void anihook_init(void) {
    logmsg(@"anihook init");
    Class c = objc_getClass("AKNativeAnisetteService");
    if (!c) { logmsg(@"no AKNativeAnisetteService"); return; }
    SEL s = sel_registerName("fetchAnisetteDataAndProvisionIfNecessary:withCompletion:");
    Method m = class_getInstanceMethod(c, s);
    if (m) { method_setImplementation(m, (IMP)hook_fetch); logmsg(@"swizzled fetch"); }
    else logmsg(@"method not found");
}
EOF
clang -dynamiclib -framework Foundation -o /tmp/anihook.dylib /tmp/anihook.m
sudo launchctl debug system/com.apple.akd --environment DYLD_INSERT_LIBRARIES=/tmp/anihook.dylib
sudo launchctl kickstart -k system/com.apple.akd
sleep 2
cat /tmp/anihook.log
