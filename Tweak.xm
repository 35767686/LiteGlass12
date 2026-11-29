#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "LGGlassView.h"
#import "LGMetalGlassView.h"
#import "LGEngine.h"
#import "LGPrefs.h"

typedef NS_ENUM(NSInteger, LGKind) { LGKindDock, LGKindFolder, LGKindBanner, LGKindOther };

static const void *kLGKey = &kLGKey;
static const void *kLGMetalKey = &kLGMetalKey;
static NSHashTable *gHosts;

static CGFloat LGRadius(UIView *v) {
    CGFloat r = v.layer.cornerRadius;
    if (r < 1) {
        for (NSString *k in @[@"cornerRadius", @"continuousCornerRadius"]) {
            if ([v respondsToSelector:NSSelectorFromString(k)]) {
                @try {
                    id n = [v valueForKey:k];
                    if ([n isKindOfClass:[NSNumber class]] && [n doubleValue] > r) r = [n doubleValue];
                } @catch (__unused NSException *e) {}
            }
        }
    }
    return r;
}

static BOOL LGParentIsGlassHost(UIView *v) {
    static NSArray *names;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        names = @[@"MTMaterialView", @"SBWallpaperEffectView",
                  @"SBFolderBackgroundView", @"SBFolderIconBackgroundView"];
    });
    UIView *p = v.superview;
    for (int i = 0; p && i < 3; i++, p = p.superview) {
        if ([names containsObject:NSStringFromClass([p class])]) return YES;
    }
    return NO;
}

static BOOL LGKindEnabled(LGKind k) {
    LGPrefs *P = [LGPrefs shared];
    switch (k) {
        case LGKindDock: return P.dock;
        case LGKindFolder: return P.folders;
        case LGKindBanner: return P.banners;
        default: return P.others;
    }
}

static void LGHideAll(UIView *host) {
    UIView *o = objc_getAssociatedObject(host, kLGKey);
    UIView *m = objc_getAssociatedObject(host, kLGMetalKey);
    if (o) o.hidden = YES;
    if (m) m.hidden = YES;
}

static void LGAttach(UIView *host, UIView *container, BOOL underContent, LGKind kind) {
    LGPrefs *P = [LGPrefs shared];
    CGSize s = host.bounds.size;
    CGSize scr = [UIScreen mainScreen].bounds.size;
    BOOL tiny = (s.width < 24 || s.height < 24);
    BOOL huge = (s.width >= scr.width - 1 && s.height >= scr.height * 0.5);

    if (!P.enabled || !LGKindEnabled(kind) || tiny || huge) { LGHideAll(host); return; }
    if (!gHosts) gHosts = [NSHashTable weakObjectsHashTable];
    [gHosts addObject:host];

    CGFloat r = LGRadius(host);
    BOOL flat = (r < 1);
    // Gercek isik kirilmasi sadece koseleri yuvarlak yuzeylerde (dock tam genislik, hafif cam kalir)
    BOOL useMetal = P.metal && !flat && kind != LGKindOther && [LGEngine shared].available;

    LGGlassView *g = objc_getAssociatedObject(host, kLGKey);
    if (useMetal) {
        if (g) g.hidden = YES;
    } else {
        if (!g) {
            g = [[LGGlassView alloc] initWithFrame:container.bounds];
            objc_setAssociatedObject(host, kLGKey, g, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            if (underContent) [container insertSubview:g atIndex:0];
            else [container addSubview:g];
        }
        g.hidden = NO;
        g.flat = flat;
        g.cornerRadius = r;
        g.intensity = P.intensity;
        if (!CGRectEqualToRect(g.frame, container.bounds)) g.frame = container.bounds;
        if (!underContent && container.subviews.lastObject != g) [container bringSubviewToFront:g];
    }

    LGMetalGlassView *m = objc_getAssociatedObject(host, kLGMetalKey);
    if (useMetal) {
        if (!m) {
            m = [[LGMetalGlassView alloc] initWithFrame:container.bounds];
            objc_setAssociatedObject(host, kLGMetalKey, m, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            if (underContent) [container insertSubview:m atIndex:0];
            else [container addSubview:m];
        }
        m.hidden = NO;
        m.cornerRadius = r;
        m.homeSurface = (kind == LGKindDock || kind == LGKindFolder);
        if (!CGRectEqualToRect(m.frame, container.bounds)) m.frame = container.bounds;
        if (!underContent && container.subviews.lastObject != m) [container bringSubviewToFront:m];
    } else if (m) {
        m.hidden = YES;
    }
}

// Bildirimler, widget'lar, Control Center, kilit ekrani
%group MT
%hook MTMaterialView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, NO, LGKindBanner);
}
%end
%end

// Dock ve diger wallpaper blur yuzeyleri
%group WP
%hook SBWallpaperEffectView
- (void)layoutSubviews {
    %orig;
    UIView *v = (UIView *)self;
    BOOL inDock = [v.superview isKindOfClass:NSClassFromString(@"SBDockView")];
    LGAttach(v, v, NO, inDock ? LGKindDock : LGKindOther);
}
%end
%end

// Acik klasor
%group FB
%hook SBFolderBackgroundView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, NO, LGKindFolder);
}
%end
%end

// Klasor ikonu
%group FI
%hook SBFolderIconBackgroundView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, NO, LGKindFolder);
}
%end
%end

// Diger tum blur'lar: sadece hafif cam
%group VE
%hook UIVisualEffectView
- (void)layoutSubviews {
    %orig;
    if (![self.effect isKindOfClass:[UIBlurEffect class]]) return;
    if (LGParentIsGlassHost((UIView *)self)) return;
    LGAttach((UIView *)self, self.contentView, YES, LGKindOther);
}
%end
%end

%ctor {
    @autoreleasepool {
        gHosts = [NSHashTable weakObjectsHashTable];
        [LGPrefs shared];
        [[NSNotificationCenter defaultCenter] addObserverForName:LGPrefsChanged object:nil
            queue:[NSOperationQueue mainQueue] usingBlock:^(NSNotification *note) {
                for (UIView *h in gHosts.allObjects) [h setNeedsLayout];
                if ([LGPrefs shared].metal) [[LGEngine shared] refresh];
            }];
        if (objc_getClass("MTMaterialView")) %init(MT);
        if (objc_getClass("SBWallpaperEffectView")) %init(WP);
        if (objc_getClass("SBFolderBackgroundView")) %init(FB);
        if (objc_getClass("SBFolderIconBackgroundView")) %init(FI);
        %init(VE);
    }
}
