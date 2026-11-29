#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// LiteGlass12 v0.1 — experimental, UIKit blur-based Dock appearance.
// This is intentionally a simple first build for testing on iOS 12.

static char LG12EffectKey;

static UIVisualEffectView *LG12EnsureGlass(UIView *host) {
    UIVisualEffectView *glass = objc_getAssociatedObject(host, &LG12EffectKey);
    if (!glass) {
        glass = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];
        glass.userInteractionEnabled = NO;
        glass.clipsToBounds = YES;
        glass.layer.cornerRadius = 18.0;
        glass.layer.masksToBounds = YES;
        objc_setAssociatedObject(host, &LG12EffectKey, glass, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [host insertSubview:glass atIndex:0];
    }
    return glass;
}

%hook SBIconDockView
- (void)layoutSubviews {
    %orig;
    UIVisualEffectView *glass = LG12EnsureGlass(self);
    glass.frame = self.bounds;
    glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self sendSubviewToBack:glass];
}
%end
