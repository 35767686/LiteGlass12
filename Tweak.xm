#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "LGGlassView.h"
#import "LGMetalGlassView.h"
#import "LGEngine.h"
#import "LGPrefs.h"

typedef NS_ENUM(NSInteger, LGKind) { LGKindDock, LGKindFolder, LGKindBanner, LGKindOther };

static const void *kLGKey = &kLGKey;
static const void *kLGMetalKey = &kLGMetalKey;
static const void *kLGReqAlpha = &kLGReqAlpha;   // sistemin istedigi alpha
static const void *kLGActive = &kLGActive;       // bu materyalde cam aktif mi
static const void *kLGInCC = &kLGInCC;           // Control Center icinde mi (onbellek)
static NSHashTable *gHosts;

#pragma mark - Yardimcilar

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


// Control Center (CCUI...) icindeki materyaller: ayar kapaliysa dokunma
static BOOL LGInControlCenter(UIView *host) {
    NSNumber *c = objc_getAssociatedObject(host, kLGInCC);
    if (c) return c.boolValue;
    if (!host.window) return NO;   // henuz hiyerarside degil, sonra tekrar bak
    BOOL found = NO;
    UIView *p = host;
    for (int i = 0; p && i < 12; i++, p = p.superview) {
        if ([NSStringFromClass([p class]) hasPrefix:@"CCUI"]) { found = YES; break; }
    }
    // Control Center'in view controller'i uzerinden de kontrol et
    if (!found) {
        UIResponder *r = host;
        for (int i = 0; r && i < 14; i++, r = [r nextResponder]) {
            if ([NSStringFromClass([r class]) hasPrefix:@"CCUI"]) { found = YES; break; }
        }
    }
    objc_setAssociatedObject(host, kLGInCC, @(found), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return found;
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

// Materyalin alpha'sini sistemden bagimsiz tut: cam aktifken carpan uygula
static CGFloat LGAdjustAlpha(UIView *v, CGFloat a) {
    objc_setAssociatedObject(v, kLGReqAlpha, @(a), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if ([objc_getAssociatedObject(v, kLGActive) boolValue]) return a * [LGPrefs shared].materialAlpha;
    return a;
}

static void LGSetActive(UIView *host, BOOL on) {
    NSNumber *req = objc_getAssociatedObject(host, kLGReqAlpha);
    if (!req) {
        req = @(host.alpha);
        objc_setAssociatedObject(host, kLGReqAlpha, req, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    objc_setAssociatedObject(host, kLGActive, @(on), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    CGFloat want = on ? req.doubleValue * [LGPrefs shared].materialAlpha : req.doubleValue;
    if (fabs(host.alpha - want) > 0.001) host.alpha = req.doubleValue;   // setAlpha hook'u carpani uygular
}

static void LGHideAll(UIView *host, BOOL sibling) {
    UIView *o = objc_getAssociatedObject(host, kLGKey);
    UIView *m = objc_getAssociatedObject(host, kLGMetalKey);
    if (o) o.hidden = YES;
    if (m) m.hidden = YES;
    if (sibling && [objc_getAssociatedObject(host, kLGActive) boolValue]) LGSetActive(host, NO);
}

// Cam view'ini dogru yere koy: kardes ise materyalin hemen ustune, degilse contentView'in en altina
static void LGPlace(UIView *v, UIView *container, UIView *host, BOOL sibling) {
    if (sibling) {
        NSArray *subs = container.subviews;
        NSUInteger hi = [subs indexOfObject:host];
        BOOL ok = (v.superview == container && hi != NSNotFound && hi + 1 < subs.count && subs[hi + 1] == v);
        if (!ok) [container insertSubview:v aboveSubview:host];
    } else if (v.superview != container) {
        [container insertSubview:v atIndex:0];
    }
}

static void LGAttach(UIView *host, UIView *content, LGKind kind) {
    LGPrefs *P = [LGPrefs shared];
    BOOL sibling = (kind != LGKindOther);
    CGSize s = host.bounds.size;
    CGSize scr = [UIScreen mainScreen].bounds.size;
    BOOL tiny = (s.width < 24 || s.height < 24);
    BOOL huge = (s.width >= scr.width - 1 && s.height >= scr.height * 0.5);

    BOOL ccOff = (!P.controlCenter && LGInControlCenter(host));
    if (!P.enabled || !LGKindEnabled(kind) || tiny || huge || ccOff || (sibling && !host.superview)) {
        LGHideAll(host, sibling);
        return;
    }
    if (!gHosts) gHosts = [NSHashTable weakObjectsHashTable];
    [gHosts addObject:host];

    UIView *container = sibling ? host.superview : content;
    CGRect fr = sibling ? host.frame : container.bounds;
    CGFloat r = LGRadius(host);
    BOOL flat = (r < 1);
    // Gercek isik kirilmasi koseleri yuvarlak yuzeylerde (dock tam genislik: hafif cam)
    BOOL useMetal = P.metal && !flat && kind != LGKindOther && [LGEngine shared].available;

    // Orijinal materyali gizle / seyrelt (sadece arka plan gorevi goren yuzeylerde)
    if (sibling) LGSetActive(host, YES);

    LGGlassView *g = objc_getAssociatedObject(host, kLGKey);
    if (useMetal) {
        if (g) g.hidden = YES;
    } else {
        if (!g) {
            g = [[LGGlassView alloc] initWithFrame:fr];
            objc_setAssociatedObject(host, kLGKey, g, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        LGPlace(g, container, host, sibling);
        g.hidden = NO;
        g.flat = flat;
        g.cornerRadius = r;
        g.intensity = P.intensity;
        // materyal gizliyken hafif zemin; ustunde ise sadece parlama
        g.fill = sibling ? [UIColor colorWithWhite:(P.tone == 2 ? 0.0 : 1.0) alpha:P.tint * 0.8] : nil;
        if (!CGRectEqualToRect(g.frame, fr)) g.frame = fr;
    }

    LGMetalGlassView *m = objc_getAssociatedObject(host, kLGMetalKey);
    if (useMetal) {
        if (!m) {
            m = [[LGMetalGlassView alloc] initWithFrame:fr];
            objc_setAssociatedObject(host, kLGMetalKey, m, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        }
        LGPlace(m, container, host, sibling);
        m.hidden = NO;
        m.cornerRadius = r;
        m.homeSurface = (kind == LGKindDock || kind == LGKindFolder);
        if (!CGRectEqualToRect(m.frame, fr)) m.frame = fr;
    } else if (m) {
        m.hidden = YES;
    }
}

#pragma mark - Hook'lar

// Bildirimler, widget'lar, Control Center, kilit ekrani
%group MT
%hook MTMaterialView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, LGKindBanner);
}
- (void)setAlpha:(CGFloat)a {
    %orig(LGAdjustAlpha((UIView *)self, a));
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
    LGAttach(v, v, inDock ? LGKindDock : LGKindOther);
}
- (void)setAlpha:(CGFloat)a {
    %orig(LGAdjustAlpha((UIView *)self, a));
}
%end
%end

// Acik klasor
%group FB
%hook SBFolderBackgroundView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, LGKindFolder);
}
- (void)setAlpha:(CGFloat)a {
    %orig(LGAdjustAlpha((UIView *)self, a));
}
%end
%end

// Klasor ikonu
%group FI
%hook SBFolderIconBackgroundView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, LGKindFolder);
}
- (void)setAlpha:(CGFloat)a {
    %orig(LGAdjustAlpha((UIView *)self, a));
}
%end
%end

// Diger tum blur'lar: orijinal kalir, ustune hafif cam
%group VE
%hook UIVisualEffectView
- (void)layoutSubviews {
    %orig;
    if (![self.effect isKindOfClass:[UIBlurEffect class]]) return;
    if (LGParentIsGlassHost((UIView *)self)) return;
    LGAttach((UIView *)self, self.contentView, LGKindOther);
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
