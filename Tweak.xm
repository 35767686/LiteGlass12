#import <UIKit/UIKit.h>
#import "LGGlassView.h"

static const NSInteger kLGTag = 0x4C47;

static void LGHideBackground(UIView *host, NSArray<NSString *> *keys) {
    for (NSString *key in keys) {
        @try {
            id v = [host valueForKey:key];
            if ([v isKindOfClass:[UIView class]]) ((UIView *)v).hidden = YES;
        } @catch (__unused NSException *e) {}
    }
}

static LGGlassView *LGInstall(UIView *host, CGRect frame, CGFloat radius) {
    LGGlassView *g = (LGGlassView *)[host viewWithTag:kLGTag];
    if (!g) {
        g = [[LGGlassView alloc] initWithCornerRadius:radius];
        g.tag = kLGTag;
        [host insertSubview:g atIndex:0];
    }
    g.cornerRadius = radius;
    g.frame = frame;
    return g;
}

// --- Dock: yüzen cam hap ---
%hook SBDockView
- (void)layoutSubviews {
    %orig;
    LGHideBackground((UIView *)self, @[@"_backgroundView"]);
    UIView *host = (UIView *)self;
    LGInstall(host, CGRectInset(host.bounds, 12, 8), 30);
}
%end

// --- Bildirim bannerları / platter'lar ---
%hook PLPlatterView
- (void)layoutSubviews {
    %orig;
    LGHideBackground((UIView *)self, @[@"_backgroundView", @"backgroundView"]);
    UIView *host = (UIView *)self;
    LGInstall(host, host.bounds, 22);
}
%end
