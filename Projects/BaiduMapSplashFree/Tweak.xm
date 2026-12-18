#import <Foundation/Foundation.h>
#import <dispatch/dispatch.h>

static NSMutableString *pending;
static BOOL logReady;

static NSString *LogPath(void) {
    NSString *dir = [NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES) firstObject];
    return [dir stringByAppendingPathComponent:@"BaiduMapSplashFree_Debug.log"];
}

static void LogEvent(NSString *event) {
    @try {
        @synchronized ([NSProcessInfo class]) {
            NSString *line = [NSString stringWithFormat:@"[%@] [daily-v6] %@\n", [NSDate date], event];
            if (!pending) pending = [NSMutableString new];
            [pending appendString:line];
            if (!logReady) return;
            NSString *path = LogPath();
            NSFileHandle *handle = [NSFileHandle fileHandleForWritingAtPath:path];
            if (!handle) {
                NSError *error = nil;
                if ([pending writeToFile:path atomically:YES encoding:NSUTF8StringEncoding error:&error])
                    [pending setString:@""];
                else NSLog(@"[BaiduMapSplashFree] %@", error);
            } else {
                @try {
                    [handle seekToEndOfFile];
                    [handle writeData:[pending dataUsingEncoding:NSUTF8StringEncoding]];
                    [pending setString:@""];
                } @finally {
                    [handle closeFile];
                }
            }
        }
    } @catch (NSException *exception) {
        NSLog(@"[BaiduMapSplashFree] %@", exception);
    }
}

%hook BMSplashServices
- (BOOL)shouldSplashShow {
    LogEvent(@"shouldSplashShow -> NO; splash blocked");
    return NO;
}
%end

%ctor {
    @autoreleasepool {
        LogEvent(@"plugin loaded");
        %init;
        LogEvent(@"hook initialization completed");
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC), dispatch_get_main_queue(), ^{
            @synchronized ([NSProcessInfo class]) {
                logReady = YES;
                LogEvent([NSString stringWithFormat:@"startup log flush; bundle=%@; path=%@", NSBundle.mainBundle.bundleIdentifier, LogPath()]);
            }
        });
    }
}
