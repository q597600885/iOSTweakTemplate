#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>
#import "Includes/Debug.h"
#define LOG_TAG @"BaiduMapSplashFree"

static void WriteStartupLog(NSString *event) {
    @try {
        TweakLog(LOG_TAG, @"[log-v4] %@; bundle=%@; log=%@", event,
                 [[NSBundle mainBundle] bundleIdentifier], GetTweakLogPath(LOG_TAG));
    } @catch (NSException *exception) {
        NSLog(@"[BaiduMapSplashFree] Log error: %@", exception);
    }
}

%hook BMSplashServices
- (BOOL)shouldSplashShow {
    WriteStartupLog(@"shouldSplashShow -> NO");
    return NO;
}
%end

%ctor {
    @autoreleasepool {
        // Logging is unconditional so bundle checks cannot suppress diagnostics.
        @try {
            ResetDebugLog(LOG_TAG);
            WriteStartupLog(@"constructor loaded");
        } @catch (NSException *exception) {
            NSLog(@"[BaiduMapSplashFree] Reset error: %@", exception);
        }
        %init;
        WriteStartupLog(@"hook initialization completed");
        [[NSNotificationCenter defaultCenter]
            addObserverForName:@"UIApplicationDidFinishLaunchingNotification"
            object:nil queue:[NSOperationQueue mainQueue]
            usingBlock:^(NSNotification *note) {
                WriteStartupLog(@"application launch completed");
            }];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            WriteStartupLog(@"main queue startup check");
        });
    }
}
