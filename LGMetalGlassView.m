#import "LGMetalGlassView.h"
#import "LGEngine.h"

@implementation LGMetalGlassView

+ (Class)layerClass { return [CAMetalLayer class]; }
- (CAMetalLayer *)metalLayer { return (CAMetalLayer *)self.layer; }

- (instancetype)initWithFrame:(CGRect)frame {
    if ((self = [super initWithFrame:frame])) {
        self.userInteractionEnabled = NO;
        self.backgroundColor = [UIColor clearColor];
        self.opaque = NO;
        CAMetalLayer *l = self.metalLayer;
        l.pixelFormat = MTLPixelFormatBGRA8Unorm;
        l.framebufferOnly = YES;
        l.opaque = NO;
        l.contentsScale = MIN([UIScreen mainScreen].scale, 2);
        l.device = [LGEngine shared].device;
        // Ekran yakalamada bu katmani gorme (kendi kendini yakalayip bozulmasin)
        @try { [l setValue:@(0x12) forKey:@"disableUpdateMask"]; } @catch (__unused NSException *e) {}
        _dirty = YES;
        _strength = 1.0;
        _lastRect = CGRectNull;
    }
    return self;
}

- (void)markDirty { _dirty = YES; }
- (void)setCornerRadius:(CGFloat)r { if (_cornerRadius != r) { _cornerRadius = r; [self markDirty]; } }

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (self.window) [[LGEngine shared] registerView:self];
    else [[LGEngine shared] unregisterView:self];
    [self markDirty];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat s = self.metalLayer.contentsScale;
    CGSize size = CGSizeMake(MAX(self.bounds.size.width * s, 1), MAX(self.bounds.size.height * s, 1));
    if (!CGSizeEqualToSize(self.metalLayer.drawableSize, size)) self.metalLayer.drawableSize = size;
    [self markDirty];
}

@end
