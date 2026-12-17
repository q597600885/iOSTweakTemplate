#import <Foundation/Foundation.h>

// Baidu Maps only. The package filter also limits injection to com.baidu.map.
%group BaiduMapSplashOnly

%hook BMSplashServices

// Keep the app's normal launch and splash cleanup callbacks intact.
- (BOOL)shouldSplashShow {
    return NO;
}

%end
%end

%ctor {
    @autoreleasepool {
        if ([[[NSBundle mainBundle] bundleIdentifier] isEqualToString:@"com.baidu.map"] &&
            NSClassFromString(@"BMSplashServices")) {
            %init(BaiduMapSplashOnly);
        }
    }
}
