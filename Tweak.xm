#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "LGGlassView.h"

static const void *kLGKey = &kLGKey;

// Köşe yuvarlaklığını bul (katmandan, yoksa view'ın kendi özelliğinden)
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

// Üst view'larından biri zaten cam alıyorsa tekrar ekleme
static BOOL LGParentIsGlassHost(UIView *v) {
    static NSArray *names;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        names = @[@"MTMaterialView", @"SBWallpaperEffectView",
                  @"SBFolderBackgroundView", @"SBFolderIconBackgroundView"];
    });
    UIView *p = v.superview;
    for (int i = 0; p && i < 3; i++, p = p.superview) {
        NSString *cn = NSStringFromClass([p class]);
        if ([names containsObject:cn]) return YES;
    }
    return NO;
}

static void LGAttach(UIView *host, UIView *container, BOOL underContent) {
    LGGlassView *g = objc_getAssociatedObject(host, kLGKey);
    CGSize s = host.bounds.size;
    CGSize scr = [UIScreen mainScreen].bounds.size;

    BOOL tiny = (s.width < 24 || s.height < 24);
    // tam ekranı kaplayan arka planlara dokunma
    BOOL huge = (s.width >= scr.width - 1 && s.height >= scr.height * 0.5);

    if (tiny || huge) {
        if (g) g.hidden = YES;
        return;
    }

    if (!g) {
        g = [[LGGlassView alloc] initWithFrame:container.bounds];
        objc_setAssociatedObject(host, kLGKey, g, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        if (underContent) [container insertSubview:g atIndex:0];
        else [container addSubview:g];
    }
    g.hidden = NO;

    CGFloat r = LGRadius(host);
    g.flat = (r < 1);
    g.cornerRadius = r;
    if (!CGRectEqualToRect(g.frame, container.bounds)) g.frame = container.bounds;
    if (!underContent && g.superview == container && container.subviews.lastObject != g) {
        [container bringSubviewToFront:g];
    }
}

// --- Materyal tabanlı yüzeyler: bildirimler, widget'lar, Control Center, kilit ekranı ---
%group MT
%hook MTMaterialView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, NO);
}
%end
%end

// --- Dock ve diğer wallpaper blur yüzeyleri ---
%group WP
%hook SBWallpaperEffectView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, NO);
}
%end
%end

// --- Açık klasör arka planı ---
%group FB
%hook SBFolderBackgroundView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, NO);
}
%end
%end

// --- Klasör ikonu arka planı ---
%group FI
%hook SBFolderIconBackgroundView
- (void)layoutSubviews {
    %orig;
    LGAttach((UIView *)self, (UIView *)self, NO);
}
%end
%end

// --- Geri kalan tüm blur'lar (uyarılar, Spotlight kartları vb.) ---
%group VE
%hook UIVisualEffectView
- (void)layoutSubviews {
    %orig;
    if (![self.effect isKindOfClass:[UIBlurEffect class]]) return;   // vibrancy'ye dokunma
    if (LGParentIsGlassHost((UIView *)self)) return;
    LGAttach((UIView *)self, self.contentView, YES);
}
%end
%end

%ctor {
    @autoreleasepool {
        if (objc_getClass("MTMaterialView")) %init(MT);
        if (objc_getClass("SBWallpaperEffectView")) %init(WP);
        if (objc_getClass("SBFolderBackgroundView")) %init(FB);
        if (objc_getClass("SBFolderIconBackgroundView")) %init(FI);
        %init(VE);
    }
}
